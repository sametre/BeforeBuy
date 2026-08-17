import SwiftUI

struct BBInsightCard: View {
    let icon: String
    let label: String
    let value: String
    var detail: String? = nil
    var tone: BBCardTone = .neutral

    var body: some View {
        BBCard(tone: tone) {
            HStack(spacing: BBSpacing.md) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(tone == .neutral ? BBColor.brand : tone.accent)
                    .frame(width: 36, height: 36)
                    .background((tone == .neutral ? BBColor.brand : tone.accent).opacity(0.14), in: RoundedRectangle(cornerRadius: BBCornerRadius.small, style: .continuous))

                VStack(alignment: .leading, spacing: 2) {
                    Text(label.uppercased())
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(BBColor.textSecondary)
                        .tracking(0.5)
                    Text(value)
                        .font(BBTypography.price(BBTypography.PriceSize.medium, weight: .semibold))
                        .monospacedDigit()
                        .foregroundStyle(BBColor.textPrimary)
                    if let detail {
                        Text(detail)
                            .font(.footnote)
                            .foregroundStyle(BBColor.textSecondary)
                    }
                }

                Spacer(minLength: 0)
            }
        }
    }
}

#Preview {
    VStack(spacing: BBSpacing.sm) {
        BBInsightCard(icon: "arrow.triangle.2.circlepath", label: "Renewal", value: "20 Aug", detail: "Automatic")
        BBInsightCard(icon: "creditcard", label: "Billing", value: "Monthly", detail: "₺478", tone: .information)
        BBInsightCard(icon: "hourglass", label: "Trial", value: "5 days", tone: .attention)
        BBInsightCard(icon: "chart.line.uptrend.xyaxis", label: "Annual cost", value: "₺5,736", tone: .ai)
    }
    .padding()
    .background(BBColor.background)
}
