import AppIntents

struct OpenPurchaseIntent: AppIntent {
    static let title: LocalizedStringResource = "Open Purchase"
    static let openAppWhenRun = true

    @Parameter(title: "Purchase ID") var purchaseID: String

    func perform() async throws -> some IntentResult & OpensIntent {
        guard let id = UUID(uuidString: purchaseID) else {
            return .result(opensIntent: OpenURLIntent(BeforeBuyDeepLink.history.url))
        }
        return .result(opensIntent: OpenURLIntent(BeforeBuyDeepLink.purchase(id).url))
    }
}

struct BeforeBuyShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: OpenAnalyzeIntent(),
            phrases: ["Analyze with \(.applicationName)", "Check a purchase with \(.applicationName)"],
            shortTitle: "Analyze Purchase",
            systemImageName: "viewfinder"
        )
        AppShortcut(
            intent: ShowUpcomingIntent(),
            phrases: ["Show my renewals in \(.applicationName)"],
            shortTitle: "Show Upcoming",
            systemImageName: "calendar.badge.clock"
        )
        AppShortcut(
            intent: ShowReturnsIntent(),
            phrases: ["Show my returns in \(.applicationName)"],
            shortTitle: "Show Returns",
            systemImageName: "arrow.uturn.left"
        )
    }
}
