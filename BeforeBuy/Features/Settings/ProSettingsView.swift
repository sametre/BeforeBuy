import StoreKit
import SwiftUI

struct ProSettingsView: View {
    let purchaseManager: PurchaseManager
    @State private var showManageSubscriptions = false

    var body: some View {
        List {
            Section {
                LabeledContent("Status", value: String(localized: "Active"))
                LabeledContent("Plan", value: planName)
            } header: {
                Text("BeforeBuy Pro")
            }

            if purchaseManager.entitlements.subscriptionState == .yearly {
                Section {
                    Button("Manage Subscription") { showManageSubscriptions = true }
                } footer: {
                    Text("Renewal and cancellation are managed securely by Apple.")
                }
            }

            Section {
                Button("Restore Purchases") {
                    Task { await purchaseManager.restorePurchases() }
                }
                .disabled(purchaseManager.state.isBusy)
            }
        }
        .navigationTitle("BeforeBuy Pro")
        .manageSubscriptionsSheet(isPresented: $showManageSubscriptions)
    }

    private var planName: String {
        switch purchaseManager.entitlements.subscriptionState {
        case .free: String(localized: "Free")
        case .yearly: String(localized: "Yearly")
        case .lifetime: String(localized: "Lifetime")
        }
    }
}
