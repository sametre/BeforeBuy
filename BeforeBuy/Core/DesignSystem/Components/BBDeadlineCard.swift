import SwiftUI

/// A "Needs Attention" row. Urgency is communicated with a colored accent
/// rail and label — never by filling the whole card in a warning color.
struct BBDeadlineCard: View {
    let title: String
    let subtitle: String
    let value: String
    var detail: String? = nil
    var tone: BBCardTone = .attention

    var body: some View {
        HStack(spacing: 0) {
            RoundedRectangle(cornerRadius: 3)
                .fill(tone.accent)
                .frame(width: 4)
                .padding(.vertical, BBSpacing.sm)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(BBTypography.cardHeadline)
                    .foregroundStyle(BBColor.textPrimary)
                Text(subtitle)
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(tone.accent)
            }
            .padding(.leading, BBSpacing.md)

            Spacer(minLength: BBSpacing.sm)

            VStack(alignment: .trailing, spacing: 2) {
                Text(value)
                    .font(.subheadline.weight(.semibold))
                    .monospacedDigit()
                    .foregroundStyle(BBColor.textPrimary)
                if let detail {
                    Text(detail)
                        .font(.caption)
                        .foregroundStyle(BBColor.textSecondary)
                }
            }
        }
        .padding(.vertical, BBSpacing.md)
        .padding(.trailing, BBSpacing.lg)
        .background(BBColor.surface, in: RoundedRectangle(cornerRadius: BBCornerRadius.card, style: .continuous))
    }
}

#Preview {
    VStack(spacing: BBSpacing.sm) {
        BBDeadlineCard(title: "Adobe Creative Cloud", subtitle: "Renews tomorrow", value: "₺478", detail: "/ month")
        BBDeadlineCard(title: "Nike", subtitle: "Return window · 2 days left", value: "₺4,999", tone: .warning)
    }
    .padding()
    .background(BBColor.background)
}
