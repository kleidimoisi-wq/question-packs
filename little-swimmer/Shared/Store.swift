import Foundation
import SwiftUI
import WatchConnectivity

/// Keeps the progress in a file on the device and shares it between
/// iPhone and Watch. Nothing is sent to the internet.
final class Store: NSObject, ObservableObject, WCSessionDelegate {
    @Published private(set) var progress = SwimProgress()

    private let file: URL
    private static let key = "progress"

    override init() {
        let folder = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        file = folder.appendingPathComponent("progress.json")
        super.init()
        readFile()
        if WCSession.isSupported() {
            WCSession.default.delegate = self
            WCSession.default.activate()
        }
    }

    // MARK: Actions

    /// Continues today's unfinished visit, or starts a new one.
    func openSession(_ lesson: Lesson) -> String {
        progress.unfinished(lesson.id, now: Date())?.id ?? UUID().uuidString
    }

    func rate(_ rating: Rating, exercise: Exercise, session: String, lesson: Lesson) {
        change { $0.rate(rating, exercise: exercise.id, session: session, lesson: lesson.id, at: Date()) }
    }

    func setGoal(_ reached: Bool, session: String, lesson: Lesson) {
        change { $0.setGoal(reached, session: session, lesson: lesson.id, at: Date()) }
    }

    func clearGoal(_ lesson: Lesson) {
        change { $0.clearGoal(lesson: lesson.id, at: Date()) }
    }

    func reset() {
        change { $0.reset(at: Date()) }
    }

    private func change(_ body: (inout SwimProgress) -> Void) {
        body(&progress)
        save()
        send()
    }

    // MARK: File

    private func readFile() {
        guard let data = try? Data(contentsOf: file) else { return }
        if let saved = try? JSONDecoder().decode(SwimProgress.self, from: data) {
            progress = saved
        } else {
            // Keep a file we can't read instead of overwriting it.
            let backup = file.deletingLastPathComponent().appendingPathComponent("progress-unreadable.json")
            try? FileManager.default.removeItem(at: backup)
            try? FileManager.default.moveItem(at: file, to: backup)
        }
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(progress) else { return }
        try? data.write(to: file, options: .atomic)
    }

    // MARK: iPhone and Watch

    private func send() {
        guard WCSession.isSupported(), WCSession.default.activationState == .activated,
              let data = try? JSONEncoder().encode(progress) else { return }
        // Waits in the system until the other device is in reach.
        try? WCSession.default.updateApplicationContext([Self.key: data])
    }

    private func receive(_ context: [String: Any]) {
        guard let data = context[Self.key] as? Data,
              let incoming = try? JSONDecoder().decode(SwimProgress.self, from: data) else { return }
        let merged = progress.merged(with: incoming)
        if merged != progress {
            progress = merged
            save()
        }
        if merged != incoming { send() }
    }

    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        let context = session.receivedApplicationContext
        DispatchQueue.main.async {
            self.receive(context)
            self.send()
        }
    }

    func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
        DispatchQueue.main.async { self.receive(applicationContext) }
    }

    #if os(iOS)
    func sessionDidBecomeInactive(_ session: WCSession) {}
    func sessionDidDeactivate(_ session: WCSession) { WCSession.default.activate() }
    #endif
}
