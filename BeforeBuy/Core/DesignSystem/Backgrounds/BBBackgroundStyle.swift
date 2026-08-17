import SwiftUI

enum BBBackgroundStyle: Sendable {
    case home, analyze, analysis, history, pro, onboarding, neutral

    var base: Color {
        switch self {
        case .pro: Color(red: 0.043, green: 0.059, blue: 0.086)
        case .analysis, .onboarding: Color(red: 1, green: 0.973, blue: 0.945)
        default: Color(red: 0.969, green: 0.973, blue: 0.988)
        }
    }

    var isAnimated: Bool { self == .analyze || self == .pro }
}

enum BBBackgroundTone {
    case orange, purple, cyan

    var color: Color {
        switch self {
        case .orange: Color(red: 1, green: 0.478, blue: 0.102)
        case .purple: Color(red: 0.545, green: 0.486, blue: 0.965)
        case .cyan: Color(red: 0.192, green: 0.776, blue: 0.831)
        }
    }
}
