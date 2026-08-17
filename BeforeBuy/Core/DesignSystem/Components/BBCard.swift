import SwiftUI

struct BBCard<Content: View>: View {
    private let padding: CGFloat
    private let tone: BBCardTone
    private let content: Content

    init(padding: CGFloat = BBSpacing.lg, tone: BBCardTone = .neutral, @ViewBuilder content: () -> Content) {
        self.padding = padding
        self.tone = tone
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: BBSpacing.sm) {
            content
        }
        .padding(padding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(tone.surface, in: RoundedRectangle(cornerRadius: BBCornerRadius.card, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: BBCornerRadius.card, style: .continuous)
                .strokeBorder(BBColor.separator, lineWidth: 0.75)
        }
        .shadow(color: .black.opacity(0.035), radius: 8, y: 3)
    }
}

#Preview {
    VStack(spacing: BBSpacing.sm) {
        BBCard {
            Text("Neutral card").font(BBTypography.cardHeadline)
        }
        BBCard(tone: .ai) {
            Text("AI-tinted card").font(BBTypography.cardHeadline)
        }
        BBCard(tone: .attention) {
            Text("Attention-tinted card").font(BBTypography.cardHeadline)
        }
    }
    .padding()
    .background(BBColor.background)
}
