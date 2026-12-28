import SwiftUI
import WatchKit

/// One exercise per screen: drawing, short instruction, three results.
/// Tap a result to go on, turn the Digital Crown to move back and forth,
/// or tap the drawing to see it large with the full instructions.
struct WatchTrainingView: View {
    @EnvironmentObject private var store: Store
    @Environment(\.dismiss) private var dismiss
    let lesson: Lesson
    @State private var session = ""
    @State private var crown = 0.0
    @State private var showsDetails = false
    @FocusState private var focused: Bool

    private var count: Int { lesson.exercises.count }
    private var page: Int { min(max(Int(crown.rounded()), 0), count) }
    private var visit: PoolSession? { store.progress.sessions[session] }

    var body: some View {
        Group {
            if page < count {
                exercisePage(lesson.exercises[page])
            } else {
                goalPage
            }
        }
        .focusable()
        .focused($focused)
        .digitalCrownRotation($crown, from: 0, through: Double(count), by: 1, sensitivity: .low,
                              isContinuous: false, isHapticFeedbackEnabled: true)
        .navigationTitle(page < count ? "\(page + 1) of \(count)" : "Goal")
        .onAppear {
            focused = true
            guard session.isEmpty else { return }
            let id = store.openSession(lesson)
            let marks = store.progress.sessions[id]?.marks ?? [:]
            session = id
            crown = Double(lesson.exercises.firstIndex { marks[$0.id] == nil } ?? count)
        }
    }

    private func exercisePage(_ exercise: Exercise) -> some View {
        VStack(spacing: 5) {
            Button { showsDetails = true } label: { picture(exercise) }
                .buttonStyle(.plain)
                .accessibilityLabel("\(exercise.title). \(exercise.cue)")
                .accessibilityHint("Shows the full instructions")
            HStack(spacing: 5) {
                ForEach(Rating.allCases, id: \.self) { rating in
                    let chosen = visit?.marks[exercise.id]?.rating == rating
                    Button {
                        store.rate(rating, exercise: exercise, session: session, lesson: lesson)
                        WKInterfaceDevice.current().play(.click)
                        crown = Double(page + 1)
                    } label: {
                        VStack(spacing: 2) {
                            Image(systemName: rating.symbol).font(.title3.weight(.bold))
                            Text(rating == .managed ? "Managed" : rating.label)
                                .font(.system(size: 12, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.7)
                        }
                        .foregroundStyle(.white)
                        .padding(.horizontal, 3)
                        .frame(maxWidth: .infinity, minHeight: 48)
                        .background(rating.color, in: RoundedRectangle(cornerRadius: 12))
                        .overlay {
                            if chosen { RoundedRectangle(cornerRadius: 12).strokeBorder(.white, lineWidth: 3) }
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(rating.label)
                }
            }
        }
        .padding(.horizontal, 4)
        .sheet(isPresented: $showsDetails, onDismiss: { focused = true }) {
            WatchExerciseDetails(exercise: exercise)
        }
    }

    /// The drawing, with the name and the short instruction over its lower
    /// edge. Small Watches leave out the name so the drawing stays visible.
    private func picture(_ exercise: Exercise) -> some View {
        GeometryReader { space in
            let compact = space.size.height < 115
            ZStack(alignment: .bottom) {
                Drawing(name: exerciseDrawings[exercise.id], radius: 0)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                VStack(alignment: .leading, spacing: 0) {
                    if !compact {
                        Text(exercise.title)
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(Color.cap)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    Text(exercise.cue)
                        .font(.system(size: compact ? 12 : 14, weight: .semibold))
                        .foregroundStyle(compact ? Color.cap : Color.white)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 8)
                .padding(.vertical, compact ? 2 : 4)
                .background(Color.ink.opacity(0.85))
            }
        }
        .background(Color.ink)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var goalPage: some View {
        VStack(alignment: .leading, spacing: 6) {
            if let goal = visit?.goal {
                Text(goal.reached ? "Well done!" : "Not yet, and that's fine.").font(.title3.weight(.bold))
                Text(goal.reached ? "She is ready for the next step." : "Repeat this lesson next time.")
                    .frame(maxHeight: .infinity, alignment: .top)
                Button("Finish") { dismiss() }.tint(.pool)
            } else {
                Text(lesson.goal)
                    .minimumScaleFactor(0.6)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                HStack(spacing: 6) {
                    goalButton("Yes", true, Rating.managed.color)
                    goalButton("Not yet", false, Rating.nearly.color)
                }
            }
        }
        .padding(.horizontal, 4)
    }

    private func goalButton(_ title: String, _ reached: Bool, _ color: Color) -> some View {
        Button {
            store.setGoal(reached, session: session, lesson: lesson)
            WKInterfaceDevice.current().play(reached ? .success : .click)
        } label: {
            Text(title)
                .font(.headline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, minHeight: 56)
                .background(color, in: RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }
}

/// Large drawing and everything the parent needs to know, to scroll through.
private struct WatchExerciseDetails: View {
    let exercise: Exercise

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                Drawing(name: exerciseDrawings[exercise.id], radius: 10)
                    .accessibilityHidden(true)
                Text(exercise.title).font(.headline).foregroundStyle(Color.cap)
                Text("«\(exercise.say)»").font(.body.weight(.semibold))
                part("How", exercise.how)
                part("You", exercise.hold)
                part("Watch for", exercise.mistake)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 4)
        }
    }

    private func part(_ title: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(title).font(.footnote.weight(.semibold)).foregroundStyle(Color.cap)
            Text(text).font(.body)
        }
    }
}
