import Foundation

nonisolated enum WidgetConstants {
    static let appGroupIdentifier = "group.com.beforebuy.shared"
    static let snapshotFilename = "beforebuy-widget-snapshot.json"

    static let upcomingKind = "BeforeBuy.Upcoming"
    static let monthlyKind = "BeforeBuy.Monthly"
    static let trialKind = "BeforeBuy.Trial"
    static let returnKind = "BeforeBuy.Return"
    static let consideringKind = "BeforeBuy.Considering"
    static let smartKind = "BeforeBuy.Smart"
    static let lockScreenKind = "BeforeBuy.LockScreen"
}

nonisolated enum WidgetPrivacyLevel: String, Codable, CaseIterable, Sendable {
    case full
    case reduced
    case minimal
}

nonisolated enum WidgetContentFilter: String, Codable, CaseIterable, Sendable {
    case all, renewals, trials, returns, considering
}

nonisolated enum WidgetPeriod: String, Codable, CaseIterable, Sendable {
    case sevenDays, thirtyDays, thisMonth
}
