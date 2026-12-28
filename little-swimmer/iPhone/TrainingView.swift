import SwiftUI
import UIKit

/// The lesson at the pool, one exercise per page.
struct TrainingView: View {
    @EnvironmentObject private var store: Store
    @Environment(\.dismiss) private var dismiss
    let lesson: Lesson
    @State private var session = ""
    @State private var page = 0

    private var visit: PoolSession? { store.progress.sessions[session] }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ProgressView(value: Double(page), total: Double(lesson.exercises.count))
                    .padding(.horizontal)
                if page < lesson.exercises.count {
                    exercisePage(lesson.exercises[page])
                } else {
                    goalPage
                }
            }
            .navigationTitle("Lesson \(lesson.id)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Close") { dismiss() } }
                ToolbarItem(placement: .primaryAction) {
                    Button("Back") { page -= 1 }.disabled(page == 0)
                }
            }
        }
        .onAppear(perform: open)
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
    }

    private func open() {
        UIApplication.shared.isIdleTimerDisabled = true
        guard session.isEmpty else { return }
        let id = store.openSession(lesson)
        let marks = store.progress.sessions[id]?.marks ?? [:]
        session = id
        page = lesson.exercises.firstIndex { marks[$0.id] == nil } ?? lesson.exercises.count
    }

    private func exercisePage(_ exercise: Exercise) -> some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text("\(exercise.part.label), \(exercise.minutes) min")
                        .font(.subheadline).foregroundStyle(.secondary)
                    Text(exercise.title).font(.largeTitle.weight(.bold))
                    ExerciseDetails(exercise: exercise)
                }
                .padding()
            }
            .id(exercise.id)
            HStack(spacing: 10) {
                ForEach(Rating.allCases, id: \.self) { rating in
                    Button {
                        store.rate(rating, exercise: exercise, session: session, lesson: lesson)
                        page += 1
                    } label: {
                        VStack(spacing: 6) {
                            Image(systemName: rating.symbol).font(.title2.weight(.bold))
                            Text(rating.label).font(.subheadline.weight(.semibold)).lineLimit(1).minimumScaleFactor(0.7)
                        }
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: 84)
                        .background(rating.color, in: RoundedRectangle(cornerRadius: 14))
                        .overlay {
                            if visit?.marks[exercise.id]?.rating == rating {
                                RoundedRectangle(cornerRadius: 14).strokeBorder(.primary, lineWidth: 4)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding()
        }
    }

    private var goalPage: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Did she reach the goal today?").font(.title.weight(.bold))
            Text(lesson.goal).font(.title3)
            Spacer()
            if visit?.goal?.reached == true {
                Text("Well done! She is ready for the next step.").font(.headline)
            } else if visit?.goal != nil {
                Text("No problem. Repeat this lesson next time.").font(.headline)
            }
            if visit?.goal != nil {
                Button("Finish") { dismiss() }.buttonStyle(BigButton(color: lesson.pool.color))
            } else {
                Button("Yes, goal reached") { store.setGoal(true, session: session, lesson: lesson) }
                    .buttonStyle(BigButton(color: Rating.managed.color))
                Button("Not yet") { store.setGoal(false, session: session, lesson: lesson) }
                    .buttonStyle(BigButton(color: Rating.nearly.color))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
    }
}

struct BigButton: ButtonStyle {
    let color: Color

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, minHeight: 60)
            .background(color.opacity(configuration.isPressed ? 0.7 : 1), in: RoundedRectangle(cornerRadius: 14))
    }
}
