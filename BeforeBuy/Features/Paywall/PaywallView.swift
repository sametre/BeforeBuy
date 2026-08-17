import SwiftUI

struct PaywallView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: PaywallViewModel
    @State private var purchaseSucceeded = false

    init(purchaseManager: PurchaseManager) {
        _viewModel = State(initialValue: PaywallViewModel(purchaseManager: purchaseManager))
    }

    var body: some View {
        BBAppBackground(style: .pro) {
            ScrollView {
                VStack(spacing: BBSpacing.xl) {
                    hero
                    features
                    plans
                    statusMessage
                    purchaseButton
                    restoreButton
                    legalCopy
                }
                .padding(.horizontal, BBSpacing.lg)
                .padding(.vertical, BBSpacing.xxl)
            }
        }
        .navigationTitle("BeforeBuy Pro")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .task {
            if viewModel.purchaseManager.products.isEmpty { await viewModel.purchaseManager.loadProducts() }
        }
        .onChange(of: viewModel.purchaseManager.state) { _, state in
            guard state == .purchased else { return }
            purchaseSucceeded = true
        }
        .sensoryFeedback(.success, trigger: purchaseSucceeded)
        .alert("Welcome to BeforeBuy Pro", isPresented: $purchaseSucceeded) {
            Button("Continue") { dismiss() }
        } message: {
            Text("Your verified Pro access is now active.")
        }
    }

    private var hero: some View {
        VStack(spacing: BBSpacing.sm) {
            Image(systemName: "checkmark.shield.fill")
                .font(.system(size: 48, weight: .semibold))
                .foregroundStyle(BBColor.brand)
                .symbolEffect(.pulse, options: .nonRepeating)
            Text("Buy smarter.\nMiss less.")
                .font(.largeTitle.bold()).multilineTextAlignment(.center)
            Text("Powerful purchase intelligence, without limits.")
                .foregroundStyle(.white.opacity(0.68)).multilineTextAlignment(.center)
        }
        .foregroundStyle(.white)
    }

    private var features: some View {
        VStack(spacing: BBSpacing.md) {
            ProFeatureRow(icon: "viewfinder", title: String(localized: "Unlimited purchase analysis"))
            ProFeatureRow(icon: "bell.badge", title: String(localized: "Unlimited smart reminders"))
            ProFeatureRow(icon: "sparkles", title: String(localized: "Advanced purchase insights"))
            ProFeatureRow(icon: "chart.bar", title: String(localized: "Future premium features"))
        }
        .padding(BBSpacing.lg)
        .background(.ultraThinMaterial.opacity(0.42), in: RoundedRectangle(cornerRadius: BBCornerRadius.card, style: .continuous))
    }

    @ViewBuilder private var plans: some View {
        if viewModel.purchaseManager.products.isEmpty, viewModel.purchaseManager.state == .loadingProducts {
            ProgressView("Loading plans…").tint(.white).foregroundStyle(.white)
        } else {
            VStack(spacing: BBSpacing.sm) {
                ForEach(viewModel.purchaseManager.products) { product in
                    ProductPlanCard(product: product, isSelected: viewModel.selectedProduct?.id == product.id) {
                        viewModel.selectedProductID = product.id
                    }
                }
            }
        }
    }

    @ViewBuilder private var statusMessage: some View {
        switch viewModel.purchaseManager.state {
        case .pending:
            Label("Purchase pending approval. Pro will unlock automatically when it completes.", systemImage: "clock")
        case .nothingToRestore:
            Label("No previous Pro purchase was found.", systemImage: "info.circle")
        case .restored:
            Label("Your purchases were restored.", systemImage: "checkmark.circle")
        case .failed(let error):
            Label(error.localizedDescription, systemImage: "exclamationmark.circle")
        default:
            EmptyView()
        }
    }

    private var purchaseButton: some View {
        Button { Task { await viewModel.purchase() } } label: {
            Group {
                if viewModel.purchaseManager.state == .purchasing { ProgressView().tint(.black) }
                else { Text(viewModel.purchaseButtonTitle).font(.headline) }
            }
            .frame(maxWidth: .infinity).padding(.vertical, BBSpacing.md)
        }
        .buttonStyle(.plain)
        .foregroundStyle(BBColor.onAccent)
        .background(BBColor.brand, in: RoundedRectangle(cornerRadius: BBCornerRadius.button, style: .continuous))
        .disabled(viewModel.selectedProduct == nil || viewModel.purchaseManager.state.isBusy)
    }

    private var restoreButton: some View {
        Button("Restore Purchases") { Task { await viewModel.purchaseManager.restorePurchases() } }
            .font(.subheadline.weight(.medium)).foregroundStyle(.white)
            .disabled(viewModel.purchaseManager.state.isBusy)
    }

    private var legalCopy: some View {
        Text("Payment is charged to your Apple Account. Yearly plans renew automatically unless cancelled. Lifetime is a one-time purchase.")
            .font(.caption2).foregroundStyle(.white.opacity(0.5)).multilineTextAlignment(.center)
    }
}
