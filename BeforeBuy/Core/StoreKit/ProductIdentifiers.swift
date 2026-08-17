import Foundation

enum BBProductID {
    static let proYearly = "com.beforebuy.pro.yearly"
    static let proLifetime = "com.beforebuy.pro.lifetime"

    static let all: Set<String> = [proYearly, proLifetime]
}

struct FreePlanLimits {
    static let monthlyAnalyses = 5
    static let activeReminders = 3
}

enum ProFeature: CaseIterable, Sendable {
    case unlimitedAnalysis
    case unlimitedReminders
    case advancedInsights
    case widgets
    case statistics
}
