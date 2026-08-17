import AppIntents

struct OpenAnalyzeIntent: AppIntent {
    static let title: LocalizedStringResource = "Analyze Purchase"
    static let description = IntentDescription("Open BeforeBuy to analyze a purchase.")
    static let openAppWhenRun = true

    func perform() async throws -> some IntentResult & OpensIntent {
        .result(opensIntent: OpenURLIntent(BeforeBuyDeepLink.analyze.url))
    }
}

struct ShowUpcomingIntent: AppIntent {
    static let title: LocalizedStringResource = "Show Upcoming Purchases"
    static let openAppWhenRun = true

    func perform() async throws -> some IntentResult & OpensIntent {
        .result(opensIntent: OpenURLIntent(BeforeBuyDeepLink.upcoming.url))
    }
}

struct ShowTrialsIntent: AppIntent {
    static let title: LocalizedStringResource = "Show Trials"
    static let openAppWhenRun = true

    func perform() async throws -> some IntentResult & OpensIntent {
        .result(opensIntent: OpenURLIntent(BeforeBuyDeepLink.trials.url))
    }
}

struct ShowReturnsIntent: AppIntent {
    static let title: LocalizedStringResource = "Show Returns"
    static let openAppWhenRun = true

    func perform() async throws -> some IntentResult & OpensIntent {
        .result(opensIntent: OpenURLIntent(BeforeBuyDeepLink.returns.url))
    }
}
