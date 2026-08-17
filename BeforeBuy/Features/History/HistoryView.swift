import SwiftUI

struct HistoryView: View {
    @State private var viewModel: HistoryViewModel
    @State private var selectedPurchase: Purchase?

    init(viewModel: HistoryViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        Group {
            if viewModel.isLoading && viewModel.purchases.isEmpty {
                BBLoadingView(message: String(localized: "Loading history"))
            } else if let errorMessage = viewModel.errorMessage {
                BBErrorView(
                    title: String(localized: "Could Not Load History"),
                    message: errorMessage,
                    primaryAction: { Task { await viewModel.load() } }
                )
            } else if viewModel.purchases.isEmpty {
                BBEmptyState(
                    systemImage: "clock.arrow.circlepath",
                    title: String(localized: "No Purchases Yet"),
                    message: String(localized: "Analyze a screenshot and BeforeBuy will keep it here.")
                )
            } else {
                list
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background { BBAdaptiveBackground(style: .history) }
        .navigationTitle("History")
        .searchable(text: $viewModel.searchText, prompt: "Search purchases")
        .navigationDestination(item: $selectedPurchase) { purchase in
            PurchaseDetailView(purchase: purchase)
        }
        .task { await viewModel.load() }
        .refreshable { await viewModel.load() }
    }

    private var list: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: BBSpacing.lg) {
                filterChips

                if viewModel.filteredPurchases.isEmpty {
                    BBEmptyState(
                        systemImage: "magnifyingglass",
                        title: String(localized: "No Results"),
                        message: String(localized: "Try a different search or filter.")
                    )
                    .padding(.top, BBSpacing.xxl)
                } else {
                    VStack(spacing: 0) {
                        ForEach(viewModel.filteredPurchases) { purchase in
                            Button { selectedPurchase = purchase } label: {
                                BBPurchaseRow(purchase: purchase)
                            }
                            .buttonStyle(.plain)
                            if purchase.id != viewModel.filteredPurchases.last?.id {
                                Divider()
                            }
                        }
                    }
                    .padding(.horizontal, BBSpacing.lg)
                    .background(BBColor.surface, in: RoundedRectangle(cornerRadius: BBCornerRadius.large, style: .continuous))
                }
            }
            .padding(.horizontal, BBSpacing.lg)
            .padding(.vertical, BBSpacing.md)
        }
    }

    private var filterChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: BBSpacing.sm) {
                ForEach(HistoryFilter.allCases) { filter in
                    Button {
                        withAnimation(BBMotion.quick) { viewModel.selectedFilter = filter }
                    } label: {
                        Text(filter.displayName)
                            .font(.subheadline.weight(.medium))
                            .padding(.horizontal, BBSpacing.md)
                            .padding(.vertical, BBSpacing.sm)
                            .background(
                                viewModel.selectedFilter == filter ? BBColor.brand : BBColor.surfaceSecondary,
                                in: Capsule()
                            )
                            .foregroundStyle(viewModel.selectedFilter == filter ? BBColor.onAccent : BBColor.textPrimary)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .scrollClipDisabled()
    }
}

#Preview {
    NavigationStack {
        HistoryView(viewModel: HistoryViewModel(purchaseRepository: MockPurchaseRepository()))
    }
}

#Preview("Empty") {
    NavigationStack {
        HistoryView(viewModel: HistoryViewModel(purchaseRepository: MockPurchaseRepository(purchases: [])))
    }
}
