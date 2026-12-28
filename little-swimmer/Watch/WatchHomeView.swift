import SwiftUI

struct WatchHomeView: View {
    @EnvironmentObject private var store: Store

    var body: some View {
        NavigationStack {
            List {
                if let next = store.progress.next {
                    NavigationLink {
                        WatchTrainingView(lesson: next)
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Drawing(name: lessonDrawings[next.id], radius: 8)
                                .accessibilityHidden(true)
                            Text(store.progress.unfinished(next.id, now: Date()) == nil ? "Start lesson \(next.id)" : "Continue lesson \(next.id)")
                                .font(.headline)
                            Text(next.title)
                            Text(next.pool.label).font(.footnote)
                        }
                        .foregroundStyle(.white)
                        .padding(.vertical, 8)
                    }
                    .listRowBackground(RoundedRectangle(cornerRadius: 12).fill(next.pool.color))
                } else {
                    Text("All 12 goals reached! The diploma is on the iPhone.").font(.headline)
                }
                let done = allLessons.filter { store.progress.isDone($0.id) }
                if !done.isEmpty {
                    Section("Practise again") {
                        ForEach(done) { lesson in
                            NavigationLink("\(lesson.id). \(lesson.title)") { WatchTrainingView(lesson: lesson) }
                        }
                    }
                }
            }
            .navigationTitle("Swimmer")
        }
    }
}
