import SwiftUI

struct ProductPlanCard: View {
    let product: StoreProduct
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: BBSpacing.md) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(isSelected ? BBColor.brand : .white.opacity(0.55))

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(product.kind == .yearly ? "YEARLY" : "LIFETIME")
                            .font(.caption.bold()).tracking(0.8)
                        if product.kind == .yearly {
                            Text("RECOMMENDED")
                                .font(.caption2.bold())
                                .padding(.horizontal, 7).padding(.vertical, 3)
                                .background(BBColor.brand, in: Capsule())
                                .foregroundStyle(BBColor.onAccent)
                        }
                    }
                    Text(product.kind == .yearly ? "BeforeBuy Pro" : "BeforeBuy Pro Forever")
                        .font(.headline)
                    Text(product.kind == .yearly ? "Renews yearly" : "One-time purchase")
                        .font(.caption).foregroundStyle(.white.opacity(0.65))
                }

                Spacer()
                Text(product.displayPrice).font(.headline).monospacedDigit()
            }
            .padding(BBSpacing.lg)
            .foregroundStyle(.white)
            .background(.white.opacity(isSelected ? 0.14 : 0.08), in: RoundedRectangle(cornerRadius: BBCornerRadius.card, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: BBCornerRadius.card, style: .continuous)
                    .strokeBorder(isSelected ? BBColor.brand : .white.opacity(0.12), lineWidth: isSelected ? 1.5 : 1)
            }
        }
        .buttonStyle(.plain)
        .accessibilityValue(isSelected ? "Selected" : "Not selected")
    }
}
