import SwiftUI

@available(iOS 18.0, *)
struct BBMeshBackground: View {
    let style: BBBackgroundStyle
    let phase: CGFloat

    var body: some View {
        MeshGradient(width: 3, height: 3, points: points, colors: colors, background: style.base, smoothsColors: true)
            .ignoresSafeArea()
    }

    private var points: [SIMD2<Float>] {
        let drift = Float(phase * 0.025)
        return [[0, 0], [0.5, 0], [1, 0], [0, 0.5], [0.5 + drift, 0.5 - drift], [1, 0.5], [0, 1], [0.5, 1], [1, 1]]
    }

    private var colors: [Color] {
        switch style {
        case .home, .history:
            [style.base, .orangeSoft, style.base, .purpleSoft, style.base, .cyanSoft, style.base, style.base, .purpleSoft]
        case .analyze:
            [.orangeSoft, style.base, .purpleSoft, style.base, style.base, style.base, .cyanSoft, style.base, .purpleSoft]
        case .analysis, .onboarding:
            [.creamSoft, style.base, .purpleSoft, style.base, style.base, style.base, style.base, .cyanSoft, style.base]
        case .pro:
            [.proIndigo, .proPurple, style.base, style.base, style.base, .proOrange, .proCyan, style.base, .proIndigo]
        case .neutral:
            Array(repeating: style.base, count: 9)
        }
    }
}

private extension Color {
    static let orangeSoft = Color(red: 1, green: 0.478, blue: 0.102).opacity(0.11)
    static let purpleSoft = Color(red: 0.545, green: 0.486, blue: 0.965).opacity(0.10)
    static let cyanSoft = Color(red: 0.192, green: 0.776, blue: 0.831).opacity(0.09)
    static let creamSoft = Color(red: 1, green: 0.973, blue: 0.945)
    static let proIndigo = Color(red: 0.357, green: 0.361, blue: 0.965).opacity(0.35)
    static let proPurple = Color(red: 0.545, green: 0.486, blue: 0.965).opacity(0.28)
    static let proOrange = Color(red: 1, green: 0.478, blue: 0.102).opacity(0.16)
    static let proCyan = Color(red: 0.192, green: 0.776, blue: 0.831).opacity(0.15)
}
