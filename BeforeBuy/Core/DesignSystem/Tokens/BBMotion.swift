import SwiftUI

/// Shared animation curves so every micro-interaction in the app moves with
/// the same rhythm instead of ad-hoc durations scattered per view.
enum BBMotion {
    static let quick = Animation.easeOut(duration: 0.18)
    static let standard = Animation.spring(response: 0.35, dampingFraction: 0.86)
    static let gentle = Animation.easeInOut(duration: 0.3)
}
