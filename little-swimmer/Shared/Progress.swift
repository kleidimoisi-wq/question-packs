import Foundation

enum Rating: String, Codable, CaseIterable {
    case managed, nearly, again

    var label: String {
        switch self {
        case .managed: return "Managed it"
        case .nearly: return "Nearly"
        case .again: return "Repeat"
        }
    }
    var symbol: String {
        switch self {
        case .managed: return "checkmark"
        case .nearly: return "circle.lefthalf.filled"
        case .again: return "arrow.counterclockwise"
        }
    }
}

struct Mark: Codable, Equatable {
    var rating: Rating
    var at: Date
}

struct GoalMark: Codable, Equatable {
    var reached: Bool
    var at: Date
}

/// One visit to the pool for one lesson.
struct PoolSession: Codable, Equatable, Identifiable {
    var id: String
    var lesson: Int
    var marks: [String: Mark] = [:]
    var goal: GoalMark?

    /// The time of the first entry.
    var start: Date {
        (marks.values.map(\.at) + [goal?.at].compactMap { $0 }).min() ?? .distantPast
    }

    /// Without everything that was entered before a reset. Nil when nothing is left.
    func after(_ reset: Date?) -> PoolSession? {
        guard let reset else { return self }
        var s = self
        s.marks = marks.filter { $0.value.at > reset }
        if let g = goal, g.at <= reset { s.goal = nil }
        return s.marks.isEmpty && s.goal == nil ? nil : s
    }
}

/// Everything the app remembers. Merging two copies always gives the same
/// result, in any order, so iPhone and Watch can both write offline.
struct SwimProgress: Codable, Equatable {
    var sessions: [String: PoolSession] = [:]
    var resetAt: Date?

    /// An unfinished lesson can be continued for this long.
    static let resumeWindow: TimeInterval = 4 * 3600

    // MARK: Writing

    mutating func rate(_ rating: Rating, exercise: String, session id: String, lesson: Int, at now: Date) {
        var s = sessions[id] ?? PoolSession(id: id, lesson: lesson)
        s.marks[exercise] = Mark(rating: rating, at: now)
        sessions[id] = s
    }

    mutating func setGoal(_ reached: Bool, session id: String, lesson: Int, at now: Date) {
        var s = sessions[id] ?? PoolSession(id: id, lesson: lesson)
        s.goal = GoalMark(reached: reached, at: now)
        sessions[id] = s
    }

    /// Takes back a reached goal, for example after a wrong tap.
    mutating func clearGoal(lesson: Int, at now: Date) {
        for (id, s) in sessions where s.lesson == lesson && s.goal?.reached == true {
            sessions[id]?.goal = GoalMark(reached: false, at: now)
        }
    }

    mutating func reset(at now: Date) {
        resetAt = now
        sessions = [:]
    }

    // MARK: Reading

    func history(_ lesson: Int) -> [PoolSession] {
        sessions.values.filter { $0.lesson == lesson }.sorted { ($0.start, $0.id) > ($1.start, $1.id) }
    }

    func isDone(_ lesson: Int) -> Bool {
        sessions.values.contains { $0.lesson == lesson && $0.goal?.reached == true }
    }

    var doneCount: Int { allLessons.filter { isDone($0.id) }.count }

    /// The first lesson whose goal is not reached yet. Nil when all are done.
    var next: Lesson? { allLessons.first { !isDone($0.id) } }

    func canTrain(_ lesson: Int) -> Bool {
        isDone(lesson) || lesson == next?.id
    }

    func unfinished(_ lesson: Int, now: Date) -> PoolSession? {
        history(lesson).first { $0.goal == nil && now.timeIntervalSince($0.start) < Self.resumeWindow }
    }

    /// Exercises that were not fully managed at the last visit.
    func practiseAgain(_ lesson: Lesson) -> [Exercise] {
        guard let last = history(lesson.id).first(where: { !$0.marks.isEmpty }) else { return [] }
        return lesson.exercises.filter { e in
            guard let mark = last.marks[e.id] else { return false }
            return mark.rating != .managed
        }
    }

    // MARK: Merging

    func merged(with other: SwimProgress) -> SwimProgress {
        var result = SwimProgress()
        result.resetAt = [resetAt, other.resetAt].compactMap { $0 }.max()
        for full in Array(sessions.values) + Array(other.sessions.values) {
            guard let s = full.after(result.resetAt) else { continue }
            guard let known = result.sessions[s.id] else { result.sessions[s.id] = s; continue }
            var both = known
            for (key, mark) in s.marks {
                guard let old = both.marks[key] else { both.marks[key] = mark; continue }
                if (mark.at, mark.rating.rawValue) > (old.at, old.rating.rawValue) { both.marks[key] = mark }
            }
            if let g = s.goal {
                if let old = both.goal {
                    if (g.at, g.reached ? 1 : 0) > (old.at, old.reached ? 1 : 0) { both.goal = g }
                } else { both.goal = g }
            }
            result.sessions[s.id] = both
        }
        return result
    }
}
