import SwiftUI

struct BBPurchaseRow: View {
    let purchase: Purchase

    var body: some View {
        HStack(spacing: BBSpacing.md) {
            VStack(alignment: .leading, spacing: 2) {
                Text(purchase.merchant ?? purchase.productName ?? "Unknown Merchant")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(BBColor.textPrimary)
                Text(subtitle)
                    .font(.footnote)
                    .foregroundStyle(BBColor.textSecondary)
            }

            Spacer(minLength: BBSpacing.sm)

            if let price = purchase.price {
                VStack(alignment: .trailing, spacing: 2) {
                    Text(price.formatted())
                        .font(.subheadline.weight(.semibold))
                        .monospacedDigit()
                        .foregroundStyle(BBColor.textPrimary)
                    if purchase.isRecurring, let cycle = purchase.billingCycle, !cycle.shortLabel.isEmpty {
                        Text("/ \(cycle.shortLabel)")
                            .font(.caption)
                            .foregroundStyle(BBColor.textSecondary)
                    }
                }
            }
        }
        .padding(.vertical, BBSpacing.sm)
        .contentShape(Rectangle())
    }

    private var subtitle: String {
        if let product = purchase.productName, purchase.merchant != nil {
            return product
        }
        return purchase.status.displayName
    }
}

#Preview {
    VStack(spacing: 0) {
        BBPurchaseRow(purchase: Purchase(merchant: "Adobe", productName: "Creative Cloud", price: Money(amount: 478, currencyCode: "TRY"), isRecurring: true, billingCycle: .monthly))
        Divider()
        BBPurchaseRow(purchase: Purchase(merchant: "Nike", productName: "Air Max", price: Money(amount: 4999, currencyCode: "TRY")))
    }
    .padding()
    .background(BBColor.background)
}
