import SwiftUI

struct AnalysisResultView: View {
    @State private var analysis: PurchaseAnalysis
    let isSaving: Bool
    let onUpdate: (PurchaseAnalysis) -> Void
    let onBought: () async -> Void
    let onIgnore: () async -> Void

    @State private var showEdit = false
    @State private var showReminder = false
    @State private var showReminderConfirmation = false

    init(
        analysis: PurchaseAnalysis,
        isSaving: Bool,
        onUpdate: @escaping (PurchaseAnalysis) -> Void,
        onBought: @escaping () async -> Void,
        onIgnore: @escaping () async -> Void
    ) {
        _analysis = State(initialValue: analysis)
        self.isSaving = isSaving
        self.onUpdate = onUpdate
        self.onBought = onBought
        self.onIgnore = onIgnore
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: BBSpacing.xxl) {
                heroSection

                if let yearly = analysis.yearlyCost {
                    realCostCard(yearly: yearly)
                    beforeBuyInsightCard(yearly: yearly)
                }

                if !analysis.warnings.isEmpty {
                    VStack(spacing: BBSpacing.sm) {
                        ForEach(analysis.warnings, id: \.self) { warning in
                            BBWarningCard(title: warning.title, message: warning.message, severity: warning.severity)
                        }
                    }
                }

                if hasInsightGridContent {
                    insightGrid
                }

                actions
            }
            .padding(.horizontal, BBSpacing.lg)
            .padding(.bottom, BBSpacing.xxxl)
        }
        .background { BBAdaptiveBackground(style: .analysis) }
        .sheet(isPresented: $showEdit) {
            EditAnalysisView(analysis: analysis) { updated in
                analysis = updated
                onUpdate(updated)
            }
        }
        .sheet(isPresented: $showReminder) {
            ReminderSheet(referenceDate: analysis.renewalDate ?? analysis.trialEndDate ?? analysis.returnDeadline ?? Date()) {
                showReminder = false
                showReminderConfirmation = true
            }
        }
        .alert("Reminder Created", isPresented: $showReminderConfirmation) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("We'll remind you before this date arrives.")
        }
        .sensoryFeedback(.success, trigger: showReminderConfirmation)
    }

    // MARK: Hero

    private var heroSection: some View {
        VStack(alignment: .leading, spacing: BBSpacing.md) {
            if let merchant = analysis.merchant {
                Text(merchant)
                    .font(BBTypography.title2)
                    .foregroundStyle(BBColor.textSecondary)
            }
            if let product = analysis.productName {
                Text(product)
                    .font(BBTypography.title1)
                    .foregroundStyle(BBColor.textPrimary)
            }
            if let price = analysis.primaryPrice {
                BBPriceLabel(
                    money: price,
                    suffix: analysis.isRecurring ? "/ \((analysis.billingCycle ?? .monthly).shortLabel)" : nil,
                    style: .hero
                )
            }
        }
        .padding(.top, BBSpacing.lg)
    }

    // MARK: Real Cost + BeforeBuy Insight

    /// Accent depends on detected purchase type: an active trial reads as
    /// informational (cyan), any other recurring plan reads as AI-analyzed
    /// (purple). One-time purchases have no yearly cost, so this card and
    /// its gradient simply don't appear for them.
    private var typeGradient: [Color] {
        analysis.trialEndDate != nil ? [BBColor.information, BBColor.ai] : [BBColor.ai, BBColor.brand]
    }

    private func realCostCard(yearly: Money) -> some View {
        BBHeroCard(
            eyebrow: String(localized: "Real Cost"),
            value: yearly.formatted(),
            subtitle: costBreakdownLabel,
            gradient: typeGradient
        )
    }

    private var costBreakdownLabel: String {
        guard let price = analysis.primaryPrice else { return String(localized: "per year") }
        let multiplier: Int
        switch analysis.billingCycle ?? .monthly {
        case .weekly: multiplier = 52
        case .monthly: multiplier = 12
        case .yearly, .oneTime, .unknown: return String(localized: "per year")
        }
        let template = String(localized: "per year · %ld × %@")
        return String(format: template, multiplier, price.formatted())
    }

    private func beforeBuyInsightCard(yearly: Money) -> some View {
        BBCard(tone: .ai) {
            HStack(spacing: 6) {
                Text("BeforeBuy Insight")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(BBColor.ai)
                Image(systemName: "sparkles")
                    .font(.caption)
                    .foregroundStyle(BBColor.ai)
            }
            Text("Keeping this subscription for 12 months will cost approximately \(yearly.formatted()).")
                .font(.subheadline)
                .foregroundStyle(BBColor.textPrimary)
        }
    }

    // MARK: Insight Grid

    private var hasInsightGridContent: Bool {
        analysis.renewalDate != nil || (analysis.isRecurring && analysis.billingCycle != nil)
            || analysis.trialEndDate != nil || analysis.shippingCost != nil || analysis.returnDeadline != nil
    }

    private var insightGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: BBSpacing.sm) {
            if let renewal = analysis.renewalDate {
                BBMetricCard(
                    label: String(localized: "Renewal"),
                    value: renewal.formatted(.dateTime.day().month(.wide)),
                    detail: analysis.automaticRenewal ? String(localized: "Automatic") : nil
                )
            }
            if analysis.isRecurring, let cycle = analysis.billingCycle, let price = analysis.primaryPrice {
                BBMetricCard(label: String(localized: "Billing"), value: cycle.displayName, detail: price.formatted(), tone: .information)
            }
            if let trial = analysis.trialEndDate {
                BBMetricCard(label: String(localized: "Trial"), value: trialLabel(for: trial), tone: .attention)
            }
            if let shipping = analysis.shippingCost {
                BBMetricCard(label: String(localized: "Shipping"), value: shipping.formatted())
            }
            if let deadline = analysis.returnDeadline {
                BBMetricCard(label: String(localized: "Return window"), value: deadline.formatted(.dateTime.day().month(.wide)), tone: .warning)
            }
        }
    }

    private func trialLabel(for date: Date) -> String {
        let days = Calendar.current.dateComponents(
            [.day],
            from: Calendar.current.startOfDay(for: Date()),
            to: Calendar.current.startOfDay(for: date)
        ).day ?? 0
        if days <= 0 { return String(localized: "Ends today") }
        if days == 1 { return String(localized: "1 day left") }
        let template = String(localized: "%ld days left")
        return String(format: template, days)
    }

    // MARK: Actions

    private var remindTitle: String {
        analysis.trialEndDate != nil ? String(localized: "Remind Before Trial Ends") : String(localized: "Remind Me")
    }

    private var actions: some View {
        VStack(spacing: BBSpacing.md) {
            HStack(spacing: BBSpacing.md) {
                BBSecondaryButton(title: remindTitle, systemImage: "bell") {
                    showReminder = true
                }
                BBPrimaryButton(title: String(localized: "I Bought It"), systemImage: "checkmark", isLoading: isSaving) {
                    Task { await onBought() }
                }
            }

            HStack {
                Button("Edit Details") { showEdit = true }
                Spacer()
                Button("Ignore", role: .destructive) {
                    Task { await onIgnore() }
                }
            }
            .font(.subheadline.weight(.medium))
            .padding(.top, BBSpacing.xs)
        }
        .padding(.top, BBSpacing.md)
    }
}

#Preview {
    AnalysisResultView(
        analysis: PreviewData.sampleAnalysis,
        isSaving: false,
        onUpdate: { _ in },
        onBought: {},
        onIgnore: {}
    )
}

#Preview("Dark") {
    AnalysisResultView(
        analysis: PreviewData.sampleAnalysis,
        isSaving: false,
        onUpdate: { _ in },
        onBought: {},
        onIgnore: {}
    )
    .preferredColorScheme(.dark)
}
