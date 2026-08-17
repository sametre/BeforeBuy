import SwiftUI

/// Compact, icon-less grid cell for the two-column insight grid — see
/// `BBInsightCard` for the larger, icon-led variant used for single
/// standout metrics.
struct BBMetricCard: View {
    let label: String
    let value: String
    var detail: String? = nil
    var tone: BBCardTone = .neutral

    var body: some View {
        BBCard(tone: tone) {
            Text(label.uppercased())
                .font(.caption.weight(.semibold))
                .foregroundStyle(BBColor.textSecondary)
                .tracking(0.4)
            Text(value)
                .font(BBTypography.price(BBTypography.PriceSize.medium, weight: .semibold))
                .foregroundStyle(BBColor.textPrimary)
                .monospacedDigit()
            if let detail {
                Text(detail)
                    .font(.footnote)
                    .foregroundStyle(BBColor.textSecondary)
            }
        }
    }
}

#Preview {
    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: BBSpacing.sm) {
        BBMetricCard(label: "Renewal", value: "20 Aug", detail: "Automatic")
        BBMetricCard(label: "Billing", value: "Monthly", detail: "₺478", tone: .information)
        BBMetricCard(label: "Trial", value: "5 days", tone: .attention)
        BBMetricCard(label: "Annual cost", value: "₺5,736", tone: .ai)
    }
    .padding()
    .background(BBColor.background)
}
