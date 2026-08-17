import SwiftUI

struct BBBackgroundOrb: View {
    let tone: BBBackgroundTone
    let size: CGFloat
    let opacity: Double
    let blur: CGFloat

    var body: some View {
        Circle()
            .fill(tone.color.opacity(opacity))
            .frame(width: size, height: size)
            .blur(radius: blur)
            .accessibilityHidden(true)
            .allowsHitTesting(false)
    }
}
