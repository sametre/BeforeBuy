import SwiftUI

/// The one visually memorable card per screen — used for Home's monthly
/// summary. Gradient is restricted to this single hero element by design.
struct BBHeroCard: View {
    let eyebrow: String
    let value: String
    let subtitle: String
    var nextLabel: String? = nil
    var nextValue: String? = nil
    var gradient: [Color] = [BBColor.brand, BBColor.attention]

    var body: some View {
        VStack(alignment: .leading, spacing: BBSpacing.sm) {
            Text(eyebrow.uppercased())
                .font(.caption.weight(.bold))
                .tracking(0.8)
                .foregroundStyle(.white.opacity(0.82))

            Text(value)
                .font(BBTypography.price(BBTypography.PriceSize.xl))
                .foregroundStyle(.white)
                .monospacedDigit()

            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.88))

            if let nextLabel, let nextValue {
                Rectangle()
                    .fill(.white.opacity(0.22))
                    .frame(height: 1)
                    .padding(.vertical, BBSpacing.xs)

                HStack {
                    Text(nextLabel)
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.75))
                    Spacer()
                    Text(nextValue)
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.white)
                }
            }
        }
        .padding(BBSpacing.xl)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            ZStack {
                LinearGradient(colors: gradient, startPoint: .topLeading, endPoint: .bottomTrailing)
                Circle().fill(.white.opacity(0.10)).frame(width: 220).offset(x: 120, y: -100)
                Circle().fill(.white.opacity(0.08)).frame(width: 150).offset(x: -110, y: 95)
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: BBCornerRadius.hero, style: .continuous))
    }
}

#Preview {
    VStack(spacing: BBSpacing.lg) {
        BBHeroCard(
            eyebrow: "This Month",
            value: "₺1,827",
            subtitle: "coming up · 3 renewals",
            nextLabel: "Next",
            nextValue: "Adobe · Tomorrow"
        )
        BBHeroCard(
            eyebrow: "You Avoided",
            value: "₺2,450",
            subtitle: "in unnecessary renewals",
            gradient: [BBColor.ai, BBColor.information]
        )
    }
    .padding()
    .background(BBColor.background)
}
