import SwiftUI

struct SettingsView: View {
    let purchaseRepository: PurchaseRepository
    let purchaseManager: PurchaseManager

    @Environment(\.dismiss) private var dismiss
    @AppStorage("bb.keepOriginalScreenshots") private var keepOriginalScreenshots = false
    @AppStorage(
        "widgetPrivacyLevel",
        store: UserDefaults(suiteName: WidgetConstants.appGroupIdentifier)
    ) private var widgetPrivacyLevel = WidgetPrivacyLevel.reduced.rawValue
    @State private var showDeleteConfirmation = false
    @State private var isDeleting = false
    @State private var deleteErrorMessage: String?

    var body: some View {
        NavigationStack {
            Form {
                Section("BeforeBuy Pro") {
                    NavigationLink {
                        if purchaseManager.isPro {
                            ProSettingsView(purchaseManager: purchaseManager)
                        } else {
                            PaywallView(purchaseManager: purchaseManager)
                        }
                    } label: {
                        HStack {
                            Label("BeforeBuy Pro", systemImage: "sparkles")
                            Spacer()
                            Text(proStatusLabel)
                                .foregroundStyle(purchaseManager.isPro ? BBColor.success : BBColor.brand)
                        }
                    }
                }

                Section("Preferences") {
                    LabeledContent("Default Currency", value: Locale.current.currency?.identifier ?? "USD")
                    LabeledContent("Language", value: Locale.current.language.languageCode?.identifier.uppercased() ?? "EN")
                }

                Section("Notifications") {
                    NavigationLink("Reminder Settings") {
                        ContentUnavailableView(
                            "Reminder Settings",
                            systemImage: "bell",
                            description: Text("Fine-tune reminder timing here soon.")
                        )
                    }
                }

                Section("Privacy") {
                    Toggle("Keep Original Screenshots", isOn: $keepOriginalScreenshots)
                    Picker("Widget Detail Level", selection: $widgetPrivacyLevel) {
                        Text("Full").tag(WidgetPrivacyLevel.full.rawValue)
                        Text("Reduced").tag(WidgetPrivacyLevel.reduced.rawValue)
                        Text("Minimal").tag(WidgetPrivacyLevel.minimal.rawValue)
                    }
                }

                Section("Data") {
                    Button(role: .destructive) {
                        showDeleteConfirmation = true
                    } label: {
                        if isDeleting {
                            ProgressView()
                        } else {
                            Text("Delete All Data")
                        }
                    }
                    .disabled(isDeleting)
                }

                Section("About") {
                    LabeledContent("Version", value: appVersion)
                }
            }
            .navigationTitle("Settings")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .confirmationDialog(
                "Delete all data?",
                isPresented: $showDeleteConfirmation,
                titleVisibility: .visible
            ) {
                Button("Delete All Data", role: .destructive) {
                    Task { await deleteAllData() }
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This removes every analyzed purchase from this device. This cannot be undone.")
            }
            .alert(
                "Could Not Delete Data",
                isPresented: Binding(
                    get: { deleteErrorMessage != nil },
                    set: { if !$0 { deleteErrorMessage = nil } }
                )
            ) {
                Button("OK") { deleteErrorMessage = nil }
            } message: {
                Text(deleteErrorMessage ?? "")
            }
        }
    }

    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }

    private var proStatusLabel: String {
        switch purchaseManager.entitlements.subscriptionState {
        case .free: String(localized: "Upgrade")
        case .yearly: String(localized: "Active · Yearly")
        case .lifetime: String(localized: "Lifetime")
        }
    }

    private func deleteAllData() async {
        isDeleting = true
        defer { isDeleting = false }
        do {
            let all = try await purchaseRepository.fetchAll()
            for purchase in all {
                try await purchaseRepository.delete(id: purchase.id)
            }
        } catch {
            deleteErrorMessage = error.localizedDescription
        }
    }
}

#Preview {
    SettingsView(purchaseRepository: MockPurchaseRepository(), purchaseManager: PurchaseManager())
}
