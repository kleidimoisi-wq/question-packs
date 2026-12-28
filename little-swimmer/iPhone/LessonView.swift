import SwiftUI

struct LessonView: View {
    @EnvironmentObject private var store: Store
    @State private var training: Lesson?
    let lesson: Lesson

    var body: some View {
        let done = store.progress.isDone(lesson.id)
        let history = store.progress.history(lesson.id)
        List {
            Section {
                Drawing(name: lessonDrawings[lesson.id], radius: 0)
                    .listRowInsets(EdgeInsets())
                    .accessibilityHidden(true)
            }
            Section("Goal") {
                Text(lesson.goal).font(.headline)
                Label(lesson.pool.label, systemImage: "figure.pool.swim")
                Label("About \(lesson.minutes) minutes", systemImage: "clock")
                Label(lesson.bring, systemImage: "bag")
            }
            Section("Safety") { Text(lesson.safety) }
            Section {
                if store.progress.canTrain(lesson.id) {
                    Button(done ? "Practise this lesson again" : "Start lesson") { training = lesson }
                        .font(.headline)
                } else if let next = store.progress.next {
                    Text("First reach the goal of lesson \(next.id), \(next.title). You can already read everything here.")
                }
            }
            Section("Exercises") {
                ForEach(lesson.exercises) { exercise in
                    DisclosureGroup {
                        ExerciseDetails(exercise: exercise)
                    } label: {
                        HStack(spacing: 12) {
                            Drawing(name: exerciseDrawings[exercise.id], radius: 8)
                                .frame(width: 80, height: 48)
                                .accessibilityHidden(true)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(exercise.title).font(.body.weight(.medium))
                                Text("\(exercise.part.label), \(exercise.minutes) min")
                                    .font(.subheadline).foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
            if !history.isEmpty {
                Section("Your visits") {
                    ForEach(history) { HistoryRow(visit: $0) }
                }
            }
            Section {
                if done {
                    Button("Goal not reached after all") { store.clearGoal(lesson) }
                } else if lesson.id == store.progress.next?.id {
                    Button("She can already do this") {
                        store.setGoal(true, session: store.openSession(lesson), lesson: lesson)
                    }
                }
            }
        }
        .navigationTitle("\(lesson.id). \(lesson.title)")
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(item: $training) { TrainingView(lesson: $0) }
    }
}

struct ExerciseDetails: View {
    let exercise: Exercise

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Drawing(name: exerciseDrawings[exercise.id])
                .frame(maxWidth: .infinity)
                .accessibilityLabel("Drawing: \(exercise.cue)")
            Text("«\(exercise.say)»")
                .font(.title3.weight(.semibold))
                .foregroundStyle(Color.ring)
                .environment(\.locale, Locale(identifier: "de_CH"))
            block("What she does", exercise.how)
            block("How you hold her", exercise.hold)
            block("Watch out for", exercise.mistake)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 6)
    }

    private func block(_ title: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title).font(.subheadline.weight(.semibold)).foregroundStyle(.secondary)
            Text(text)
        }
    }
}

private struct HistoryRow: View {
    let visit: PoolSession

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(visit.start, format: .dateTime.weekday().day().month().hour().minute())
            HStack(spacing: 14) {
                ForEach(Rating.allCases, id: \.self) { rating in
                    let count = visit.marks.values.filter { $0.rating == rating }.count
                    if count > 0 {
                        Label("\(count) \(rating.label)", systemImage: rating.symbol)
                    }
                }
            }
            .font(.footnote)
            .foregroundStyle(.secondary)
            if let goal = visit.goal {
                Text(goal.reached ? "Goal reached" : "Goal not reached yet")
                    .font(.footnote.weight(.semibold))
            }
        }
    }
}
