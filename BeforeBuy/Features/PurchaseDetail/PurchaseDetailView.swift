import SwiftUI

struct PurchaseDetailView: View {
    let purchase: Purchase
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            BBAppBar(
                title: purchase.merchant ?? purchase.productName ?? String(localized: "Purchase"),
                leadingIcon: "chevron.left",
                leadingAction: { dismiss() }
            )

            ScrollView {
                VStack(alignment: .leading, spacing: BBSpacing.xxl) {
                    header

                    if let analysis = purchase.analysis, !analysis.warnings.isEmpty {
                        VStack(spacing: BBSpacing.sm) {
                            ForEach(analysis.warnings, id: \.self) { warning in
                                BBWarningCard(title: warning.title, message: warning.message, severity: warning.severity)
                            }
                        }
                    }

                    infoCards
                }
                .padding(.horizontal, BBSpacing.lg)
                .padding(.bottom, BBSpacing.xxxl)
            }
        }
        .background(BBColor.background)
        .toolbar(.hidden, for: .navigationBar)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: BBSpacing.sm) {
            HStack(alignment: .top) {
                if let merchant = purchase.merchant {
                    Text(merchant)
                        .font(BBTypography.title2)
                        .foregroundStyle(BBColor.textSecondary)
                }
                Spacer()
                BBStatusBadge(status: purchase.status)
            }
            if let product = purchase.productName {
                Text(product)
                    .font(BBTypography.title1)
                    .foregroundStyle(BBColor.textPrimary)
            }
            if let price = purchase.price {
                BBPriceLabel(
                    money: price,
                    suffix: (purchase.isRecurring && purchase.billingCycle.map { !$0.shortLabel.isEmpty } == true)
                        ? "/ \(purchase.billingCycle!.shortLabel)" : nil,
                    style: .hero
                )
            }
        }
        .padding(.top, BBSpacing.lg)
    }

    @ViewBuilder
    private var infoCards: some View {
        VStack(spacing: BBSpacing.sm) {
            if let renewal = purchase.renewalDate {
                BBInsightCard(
                    icon: "arrow.triangle.2.circlepath",
                    label: String(localized: "Renewal"),
                    value: renewal.formatted(.dateTime.day().month(.wide))
                )
            }
            if let trial = purchase.trialEndDate {
                BBInsightCard(
                    icon: "hourglass",
                    label: String(localized: "Free trial ends"),
                    value: trial.formatted(.dateTime.day().month(.wide)),
                    tone: .attention
                )
            }
            if let returnDeadline = purchase.returnDeadline {
                BBInsightCard(
                    icon: "arrow.uturn.left",
                    label: String(localized: "Return window"),
                    value: returnDeadline.formatted(.dateTime.day().month(.wide))
                )
            }
            if let shipping = purchase.shippingCost {
                BBInsightCard(icon: "shippingbox", label: String(localized: "Shipping"), value: shipping.formatted())
            }
            if let purchaseDate = purchase.purchaseDate {
                BBInsightCard(
                    icon: "calendar",
                    label: String(localized: "Purchased"),
                    value: purchaseDate.formatted(.dateTime.day().month(.wide))
                )
            }
        }
    }
}

#Preview {
    NavigationStack {
        PurchaseDetailView(purchase: PreviewData.adobe)
    }
}
