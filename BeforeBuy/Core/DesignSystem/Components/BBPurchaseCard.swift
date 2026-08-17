import SwiftUI

/// Horizontal-scroll "Considering" card — reads as shopping, not finance.
struct BBPurchaseCard: View {
    let merchant: String
    let product: String
    let price: String
    let statusLabel: String
    var tone: BBCardTone = .neutral

    var body: some View {
        VStack(alignment: .leading, spacing: BBSpacing.sm) {
            Text(merchant)
                .font(.caption.weight(.semibold))
                .foregroundStyle(BBColor.textSecondary)
            Text(product)
                .font(BBTypography.cardHeadline)
                .foregroundStyle(BBColor.textPrimary)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: BBSpacing.sm)

            Text(price)
                .font(BBTypography.price(BBTypography.PriceSize.medium, weight: .semibold))
                .monospacedDigit()
                .foregroundStyle(BBColor.textPrimary)
            Text(statusLabel)
                .font(.caption.weight(.medium))
                .foregroundStyle(tone == .neutral ? BBColor.brand : tone.accent)
        }
        .padding(BBSpacing.lg)
        .frame(width: 168, height: 150, alignment: .leading)
        .background(tone.surface, in: RoundedRectangle(cornerRadius: BBCornerRadius.card, style: .continuous))
    }
}

#Preview {
    ScrollView(.horizontal) {
        HStack(spacing: BBSpacing.sm) {
            BBPurchaseCard(merchant: "Nike", product: "Air Max 270", price: "₺4,999", statusLabel: "Considering")
            BBPurchaseCard(merchant: "Apple", product: "AirPods Pro", price: "₺10,999", statusLabel: "Considering", tone: .information)
        }
        .padding()
    }
    .background(BBColor.background)
}
