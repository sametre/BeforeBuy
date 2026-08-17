import SwiftUI

struct EditAnalysisView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var draft: PurchaseAnalysis
    let onSave: (PurchaseAnalysis) -> Void

    @State private var priceText: String
    @State private var currencyCode: String
    @State private var hasTrialDate: Bool
    @State private var hasRenewalDate: Bool
    @State private var hasReturnDeadline: Bool

    init(analysis: PurchaseAnalysis, onSave: @escaping (PurchaseAnalysis) -> Void) {
        _draft = State(initialValue: analysis)
        self.onSave = onSave
        _priceText = State(initialValue: analysis.primaryPrice.map { "\($0.amount)" } ?? "")
        _currencyCode = State(initialValue: analysis.primaryPrice?.currencyCode ?? Locale.current.currency?.identifier ?? "USD")
        _hasTrialDate = State(initialValue: analysis.trialEndDate != nil)
        _hasRenewalDate = State(initialValue: analysis.renewalDate != nil)
        _hasReturnDeadline = State(initialValue: analysis.returnDeadline != nil)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Purchase") {
                    TextField("Merchant", text: Binding($draft.merchant, replacingNilWith: ""))
                    TextField("Product", text: Binding($draft.productName, replacingNilWith: ""))
                }

                Section("Price") {
                    HStack {
                        TextField("Amount", text: $priceText)
                            .keyboardType(.decimalPad)
                        TextField("Currency", text: $currencyCode)
                            .frame(width: 70)
                            .textInputAutocapitalization(.characters)
                    }
                    Toggle("Recurring", isOn: $draft.isRecurring)
                    if draft.isRecurring {
                        Picker("Billing Frequency", selection: Binding($draft.billingCycle, replacingNilWith: .monthly)) {
                            ForEach(BillingCycle.allCases, id: \.self) { cycle in
                                Text(cycle.displayName).tag(cycle)
                            }
                        }
                        Toggle("Renews Automatically", isOn: $draft.automaticRenewal)
                    }
                }

                Section("Important Dates") {
                    Toggle("Free Trial Ends", isOn: $hasTrialDate)
                    if hasTrialDate {
                        DatePicker("Trial End Date", selection: Binding($draft.trialEndDate, replacingNilWith: Date()), displayedComponents: .date)
                    }
                    Toggle("Renewal Date", isOn: $hasRenewalDate)
                    if hasRenewalDate {
                        DatePicker("Renewal Date", selection: Binding($draft.renewalDate, replacingNilWith: Date()), displayedComponents: .date)
                    }
                    Toggle("Return Deadline", isOn: $hasReturnDeadline)
                    if hasReturnDeadline {
                        DatePicker("Return Deadline", selection: Binding($draft.returnDeadline, replacingNilWith: Date()), displayedComponents: .date)
                    }
                }
            }
            .navigationTitle("Edit Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        applyPriceEdits()
                        if !hasTrialDate { draft.trialEndDate = nil }
                        if !hasRenewalDate { draft.renewalDate = nil }
                        if !hasReturnDeadline { draft.returnDeadline = nil }
                        onSave(draft)
                        dismiss()
                    }
                }
            }
        }
    }

    private func applyPriceEdits() {
        guard let amount = Decimal(string: priceText) else { return }
        let money = Money(amount: amount, currencyCode: currencyCode)
        if draft.isRecurring {
            draft.recurringPrice = money
        } else {
            draft.detectedPrice = money
        }
    }
}

#Preview {
    EditAnalysisView(analysis: PreviewData.sampleAnalysis, onSave: { _ in })
}
