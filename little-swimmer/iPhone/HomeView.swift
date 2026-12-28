import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: Store
    @AppStorage("safetySeen") private var safetySeen = false
    @State private var showSafety = false
    @State private var askReset = false
    @State private var training: Lesson?

    var body: some View {
        NavigationStack {
            List {
                Section {
                    if let next = store.progress.next {
                        NextCard(lesson: next) { training = next }
                    } else {
                        NavigationLink {
                            DiplomaView()
                        } label: {
                            Label("All 12 goals reached. Show the diploma", systemImage: "rosette")
                                .font(.headline)
                                .padding(.vertical, 8)
                        }
                    }
                }
                Section {
                    ForEach(allLessons) { lesson in
                        NavigationLink {
                            LessonView(lesson: lesson)
                        } label: {
                            LessonRow(lesson: lesson)
                        }
                    }
                } header: {
                    Text("Lessons")
                } footer: {
                    Text("\(store.progress.doneCount) of \(allLessons.count) goals reached. Repeating a lesson is normal.")
                }
                Section {
                    Button("Delete all progress", role: .destructive) { askReset = true }
                }
            }
            .navigationTitle("Little Swimmer")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showSafety = true } label: {
                        Label("Safety rules", systemImage: "lifepreserver")
                    }
                }
            }
            .sheet(isPresented: $showSafety, onDismiss: { safetySeen = true }) { SafetyView() }
            .fullScreenCover(item: $training) { TrainingView(lesson: $0) }
            .confirmationDialog("Delete all progress on iPhone and Watch?", isPresented: $askReset, titleVisibility: .visible) {
                Button("Delete", role: .destructive) { store.reset() }
            }
            .onAppear { if !safetySeen { showSafety = true } }
        }
    }
}

private struct NextCard: View {
    @EnvironmentObject private var store: Store
    let lesson: Lesson
    let start: () -> Void

    var body: some View {
        let again = store.progress.practiseAgain(lesson)
        VStack(alignment: .leading, spacing: 10) {
            Drawing(name: lessonDrawings[lesson.id])
                .frame(maxWidth: .infinity)
                .accessibilityHidden(true)
            Text("Next: lesson \(lesson.id)")
                .font(.subheadline.weight(.semibold))
            Text(lesson.title)
                .font(.title.weight(.bold))
            Text(lesson.goal)
            Text("\(lesson.pool.label), about \(lesson.minutes) minutes")
                .font(.subheadline)
            if !again.isEmpty {
                Text("Practise again: " + again.map(\.title).joined(separator: ", "))
                    .font(.subheadline)
            }
            Button(action: start) {
                Text(store.progress.unfinished(lesson.id, now: Date()) == nil ? "Start lesson" : "Continue lesson")
                    .font(.headline)
                    .foregroundStyle(lesson.pool.color)
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .background(.white, in: RoundedRectangle(cornerRadius: 12))
            }
            .buttonStyle(.plain)
            .padding(.top, 4)
        }
        .foregroundStyle(.white)
        .padding(.vertical, 10)
        .listRowBackground(lesson.pool.color)
    }
}

private struct LessonRow: View {
    @EnvironmentObject private var store: Store
    let lesson: Lesson

    var body: some View {
        let done = store.progress.isDone(lesson.id)
        HStack(spacing: 14) {
            ZStack {
                Circle().fill(done ? Rating.managed.color : lesson.pool.color.opacity(0.15))
                if done {
                    Image(systemName: "checkmark").font(.subheadline.weight(.bold)).foregroundStyle(.white)
                } else {
                    Text("\(lesson.id)").font(.subheadline.weight(.bold)).foregroundStyle(.primary)
                }
            }
            .frame(width: 34, height: 34)
            VStack(alignment: .leading, spacing: 2) {
                Text(lesson.title).font(.body.weight(.medium))
                Text(lesson.pool.label).font(.subheadline).foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Lesson \(lesson.id), \(lesson.title), \(lesson.pool.label)\(done ? ", goal reached" : "")")
    }
}

struct SafetyView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List(safetyRules, id: \.self) { rule in
                Text(rule).padding(.vertical, 4)
            }
            .navigationTitle("Safety first")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("OK") { dismiss() } }
            }
        }
    }
}
