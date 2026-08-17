import SwiftUI

struct BBAdaptiveBackground: View {
    let style: BBBackgroundStyle
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var phase: CGFloat = -1

    var body: some View {
        Group {
            if #available(iOS 18.0, *) { BBMeshBackground(style: style, phase: phase) } else { fallback }
        }
        .onAppear {
            guard style.isAnimated, !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 14).repeatForever(autoreverses: true)) { phase = 1 }
        }
    }

    private var fallback: some View {
        ZStack {
            style.base
            BBBackgroundOrb(tone: .orange, size: 320, opacity: style == .pro ? 0.12 : 0.08, blur: 80).offset(x: 170, y: -320)
            BBBackgroundOrb(tone: .purple, size: 380, opacity: style == .pro ? 0.22 : 0.07, blur: 100).offset(x: -190, y: 20)
            BBBackgroundOrb(tone: .cyan, size: 340, opacity: 0.07, blur: 90).offset(x: 150, y: 360)
        }
        .ignoresSafeArea()
    }
}
