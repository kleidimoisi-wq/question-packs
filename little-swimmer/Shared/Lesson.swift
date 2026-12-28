import Foundation

enum Pool: String {
    case shallow, deep, both

    var label: String {
        switch self {
        case .shallow: return "Shallow pool"
        case .deep: return "Deep pool, with you"
        case .both: return "Shallow, then deep"
        }
    }
}

enum Part: String {
    case warmUp, practice, game, calm

    var label: String {
        switch self {
        case .warmUp: return "Warm-up"
        case .practice: return "Practice"
        case .game: return "Game"
        case .calm: return "Calm finish"
        }
    }
}

struct Exercise: Identifiable {
    let id: String
    let part: Part
    let minutes: Int
    let title: String
    /// Very short text for the Watch.
    let cue: String
    let how: String
    let hold: String
    let mistake: String
    /// A short German phrase to say to the child.
    let say: String
}

struct Lesson: Identifiable {
    let id: Int
    let title: String
    let pool: Pool
    let goal: String
    let bring: String
    let safety: String
    let exercises: [Exercise]

    var minutes: Int { exercises.reduce(0) { $0 + $1.minutes } }
}
