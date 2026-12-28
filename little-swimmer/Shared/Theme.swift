import SwiftUI

extension Color {
    static let pool = Color(red: 0.00, green: 0.47, blue: 0.66)
    static let deepPool = Color(red: 0.05, green: 0.24, blue: 0.47)
    static let cap = Color(red: 1.00, green: 0.78, blue: 0.17)
    static let ink = Color(red: 0.02, green: 0.13, blue: 0.27)
    static let ring = Color(red: 0.93, green: 0.42, blue: 0.13)
}

extension Rating {
    var color: Color {
        switch self {
        case .managed: return Color(red: 0.10, green: 0.53, blue: 0.30)
        case .nearly: return Color(red: 0.72, green: 0.45, blue: 0.00)
        case .again: return Color(red: 0.75, green: 0.22, blue: 0.20)
        }
    }
}

extension Pool {
    var color: Color { self == .shallow ? .pool : .deepPool }
}
