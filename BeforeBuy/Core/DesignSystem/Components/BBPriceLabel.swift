import SwiftUI

struct BBPriceLabel: View {
    enum Style { case xl, hero, large, medium }

    let money: Money
    var suffix: String? = nil
    var style: Style = .hero
    var color: Color = BBColor.textPrimary

    @ScaledMetric(relativeTo: .largeTitle) private var xlSize = BBTypography.PriceSize.xl
    @ScaledMetric(relativeTo: .largeTitle) private var heroSize = BBTypography.PriceSize.hero
    @ScaledMetric(relativeTo: .title) private var largeSize = BBTypography.PriceSize.large
    @ScaledMetric(relativeTo: .title3) private var mediumSize = BBTypography.PriceSize.medium

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: BBSpacing.xs) {
            Text(money.formatted())
                .font(BBTypography.price(size))
                .monospacedDigit()
                .foregroundStyle(color)
            if let suffix {
                Text(suffix)
                    .font(.subheadline)
                    .foregroundStyle(color.opacity(0.7))
            }
        }
    }

    private var size: CGFloat {
        switch style {
        case .xl: xlSize
        case .hero: heroSize
        case .large: largeSize
        case .medium: mediumSize
        }
    }
}

#Preview {
    VStack(alignment: .leading, spacing: BBSpacing.md) {
        BBPriceLabel(money: Money(amount: 1827, currencyCode: "TRY"), style: .xl)
        BBPriceLabel(money: Money(amount: 478, currencyCode: "TRY"), suffix: "/ month", style: .hero)
        BBPriceLabel(money: Money(amount: 5736, currencyCode: "TRY"), style: .large)
        BBPriceLabel(money: Money(amount: 4999, currencyCode: "TRY"), style: .medium)
        BBPriceLabel(money: Money(amount: 5736, currencyCode: "TRY"), style: .large, color: .white)
            .padding()
            .background(BBColor.ai, in: RoundedRectangle(cornerRadius: BBCornerRadius.card))
    }
    .padding()
    .background(BBColor.background)
}
