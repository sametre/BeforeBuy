import SwiftUI

struct HomeView: View {
    @Environment(AppRouter.self) private var router
    @Environment(PurchaseManager.self) private var purchaseManager
    @State private var viewModel: HomeViewModel
    @State private var showSettings = false
    @State private var selectedPurchase: Purchase?

    init(viewModel: HomeViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: BBSpacing.xxl) {
                header

                if viewModel.isLoading && !viewModel.hasAnyData {
                    BBLoadingView(message: String(localized: "Loading your purchases"))
                        .padding(.top, BBSpacing.xxxl)
                } else if let errorMessage = viewModel.errorMessage {
                    BBErrorView(
                        title: String(localized: "Could Not Load Purchases"),
                        message: errorMessage,
                        primaryAction: { Task { await viewModel.load() } }
                    )
                } else {
                    content
                }
            }
            .padding(.horizontal, BBSpacing.lg)
            .padding(.bottom, BBSpacing.xxxl)
        }
        .background { BBAdaptiveBackground(style: .home) }
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $showSettings) {
            SettingsView(
                purchaseRepository: viewModel.purchaseRepository,
                purchaseManager: purchaseManager
            )
        }
        .onChange(of: showSettings) { _, isPresented in
            if !isPresented {
                Task { await viewModel.load() }
            }
        }
        .navigationDestination(item: $selectedPurchase) { purchase in
            PurchaseDetailView(purchase: purchase)
        }
        .refreshable { await viewModel.load() }
        .task { await viewModel.load() }
        .onChange(of: router.pendingPurchaseID) { _, id in
            guard let id else { return }
            Task {
                selectedPurchase = try? await viewModel.purchaseRepository.fetch(id: id)
                router.pendingPurchaseID = nil
            }
        }
    }

    // MARK: Header

    private var header: some View {
        VStack(alignment: .leading, spacing: BBSpacing.xs) {
            HStack {
                Text("BEFOREBUY")
                    .font(.system(size: 12, weight: .bold))
                    .tracking(1.2)
                    .foregroundStyle(BBColor.brand)
                Spacer()
                BBIconButton(systemImage: "gearshape", action: { showSettings = true })
                    .accessibilityLabel("Settings")
            }
            Text(greeting)
                .font(.system(size: 26, weight: .bold))
                .foregroundStyle(BBColor.textPrimary)
            Text("Know what's worth your attention.")
                .font(.subheadline)
                .foregroundStyle(BBColor.textSecondary)
        }
        .padding(.top, BBSpacing.sm)
    }

    private var greeting: String {
        switch Calendar.current.component(.hour, from: Date()) {
        case 5..<12: String(localized: "Good morning")
        case 12..<17: String(localized: "Good afternoon")
        default: String(localized: "Good evening")
        }
    }

    // MARK: Content

    @ViewBuilder
    private var content: some View {
        heroCard
        quickActions

        if !viewModel.needsAttention.isEmpty {
            needsAttentionSection
        }

        if !viewModel.considering.isEmpty {
            consideringSection
        }

        recentSection
    }

    private var heroCard: some View {
        BBHeroCard(
            eyebrow: String(localized: "This Month"),
            value: viewModel.upcomingTotal?.formatted() ?? "—",
            subtitle: heroSubtitle,
            nextLabel: viewModel.nextUpcoming != nil ? String(localized: "Next") : nil,
            nextValue: viewModel.nextUpcoming.map(nextValueLabel)
        )
    }

    private var heroSubtitle: String {
        let count = viewModel.upcomingWithin30Days.count
        guard count > 0 else { return String(localized: "coming up in the next 30 days") }
        if count == 1 { return String(localized: "coming up · 1 renewal") }
        let template = String(localized: "coming up · %ld renewals")
        return String(format: template, count)
    }

    private func nextValueLabel(for purchase: Purchase) -> String {
        let name = purchase.merchant ?? purchase.productName ?? String(localized: "Purchase")
        guard let date = purchase.earliestUpcomingDeadline?.date else { return name }
        let days = Calendar.current.dateComponents(
            [.day],
            from: Calendar.current.startOfDay(for: Date()),
            to: Calendar.current.startOfDay(for: date)
        ).day ?? 0
        let when: String
        if days <= 0 {
            when = String(localized: "Today")
        } else if days == 1 {
            when = String(localized: "Tomorrow")
        } else {
            let template = String(localized: "in %ld days")
            when = String(format: template, days)
        }
        return "\(name) · \(when)"
    }

    // MARK: Quick Actions

    private var quickActions: some View {
        HStack(spacing: BBSpacing.sm) {
            quickActionTile(title: String(localized: "Analyze"), systemImage: "viewfinder", tone: .brand) {
                router.openAnalyze(intent: .pickScreenshot)
            }
            quickActionTile(title: String(localized: "Paste Link"), systemImage: "link", tone: .ai) {
                router.openAnalyze(intent: .pasteLink)
            }
            quickActionTile(title: String(localized: "Add Manually"), systemImage: "square.and.pencil", tone: .information) {
                router.openAnalyze()
            }
        }
    }

    private func quickActionTile(title: String, systemImage: String, tone: BBCardTone, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: BBSpacing.sm) {
                Image(systemName: systemImage)
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundStyle(tone.accent)
                    .frame(width: 44, height: 44)
                    .background(tone.surface, in: RoundedRectangle(cornerRadius: BBCornerRadius.medium, style: .continuous))
                Text(title)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(BBColor.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, BBSpacing.md)
            .background(BBColor.surface, in: RoundedRectangle(cornerRadius: BBCornerRadius.card, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    // MARK: Needs Attention

    private var needsAttentionSection: some View {
        VStack(alignment: .leading, spacing: BBSpacing.md) {
            BBSectionHeader(title: String(localized: "Needs attention"))
            VStack(spacing: BBSpacing.sm) {
                ForEach(viewModel.needsAttention) { purchase in
                    Button { selectedPurchase = purchase } label: {
                        BBDeadlineCard(
                            title: purchase.merchant ?? purchase.productName ?? String(localized: "Unknown Merchant"),
                            subtitle: attentionSubtitle(for: purchase),
                            value: purchase.price?.formatted() ?? "",
                            detail: billingDetail(for: purchase),
                            tone: purchase.earliestUpcomingDeadline?.kind == .returnWindow ? .warning : .attention
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func attentionSubtitle(for purchase: Purchase) -> String {
        guard let deadline = purchase.earliestUpcomingDeadline else { return "" }
        let days = Calendar.current.dateComponents(
            [.day],
            from: Calendar.current.startOfDay(for: Date()),
            to: Calendar.current.startOfDay(for: deadline.date)
        ).day ?? 0
        let noun: String
        switch deadline.kind {
        case .trial: noun = String(localized: "Trial ends")
        case .renewal: noun = String(localized: "Renews")
        case .returnWindow: noun = String(localized: "Return window")
        }
        if days <= 0 { return String(format: String(localized: "%@ today"), noun) }
        if days == 1 { return String(format: String(localized: "%@ tomorrow"), noun) }
        let template = String(localized: "%@ · %ld days left")
        return String(format: template, noun, days)
    }

    private func billingDetail(for purchase: Purchase) -> String? {
        guard purchase.isRecurring, let cycle = purchase.billingCycle, !cycle.shortLabel.isEmpty else { return nil }
        return "/ \(cycle.shortLabel)"
    }

    // MARK: Considering

    private var consideringSection: some View {
        VStack(alignment: .leading, spacing: BBSpacing.md) {
            BBSectionHeader(title: String(localized: "Considering"))
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: BBSpacing.sm) {
                    ForEach(viewModel.considering) { purchase in
                        Button { selectedPurchase = purchase } label: {
                            BBPurchaseCard(
                                merchant: purchase.merchant ?? String(localized: "Unknown"),
                                product: purchase.productName ?? purchase.status.displayName,
                                price: purchase.price?.formatted() ?? "—",
                                statusLabel: purchase.status.displayName
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .scrollClipDisabled()
        }
    }

    // MARK: Recent

    private var recentSection: some View {
        VStack(alignment: .leading, spacing: BBSpacing.md) {
            BBSectionHeader(title: String(localized: "Recent Activity"))
            if viewModel.recent.isEmpty {
                BBEmptyState(
                    systemImage: "tray",
                    title: String(localized: "No Purchases Yet"),
                    message: String(localized: "Analyze a screenshot to start building your purchase history.")
                )
            } else {
                VStack(spacing: 0) {
                    ForEach(viewModel.recent) { purchase in
                        Button { selectedPurchase = purchase } label: {
                            BBPurchaseRow(purchase: purchase)
                        }
                        .buttonStyle(.plain)
                        if purchase.id != viewModel.recent.last?.id {
                            Divider()
                        }
                    }
                }
                .padding(.horizontal, BBSpacing.lg)
                .background(BBColor.surface, in: RoundedRectangle(cornerRadius: BBCornerRadius.card, style: .continuous))
            }
        }
    }
}

#Preview("Home") {
    NavigationStack {
        HomeView(viewModel: HomeViewModel(purchaseRepository: MockPurchaseRepository()))
    }
    .environment(AppRouter())
    .environment(PurchaseManager())
}

#Preview("Home - Empty") {
    NavigationStack {
        HomeView(viewModel: HomeViewModel(purchaseRepository: MockPurchaseRepository(purchases: [])))
    }
    .environment(AppRouter())
    .environment(PurchaseManager())
}

#Preview("Home - Dark") {
    NavigationStack {
        HomeView(viewModel: HomeViewModel(purchaseRepository: MockPurchaseRepository()))
    }
    .environment(AppRouter())
    .environment(PurchaseManager())
    .preferredColorScheme(.dark)
}
