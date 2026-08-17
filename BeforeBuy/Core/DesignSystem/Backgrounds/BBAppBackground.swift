import SwiftUI

struct BBAppBackground<Content: View>: View {
    let style: BBBackgroundStyle
    @ViewBuilder let content: Content

    init(style: BBBackgroundStyle = .neutral, @ViewBuilder content: () -> Content) {
        self.style = style
        self.content = content()
    }

    var body: some View {
        ZStack {
            BBAdaptiveBackground(style: style)
            content
        }
    }
}
