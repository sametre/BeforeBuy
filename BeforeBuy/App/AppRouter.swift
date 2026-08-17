import Foundation
import Observation

enum AppTab: Hashable {
    case home
    case analyze
    case history
}

enum AnalyzeIntent: Equatable {
    case pickScreenshot
    case pasteLink
}

/// Shared cross-tab navigation coordinator. Lets Home's Quick Actions jump
/// straight into the Analyze flow with intent, without Home and Analyze
/// needing to know about each other directly.
@MainActor
@Observable
final class AppRouter {
    var selectedTab: AppTab = .home
    var pendingAnalyzeIntent: AnalyzeIntent?
    var pendingPurchaseID: UUID?

    func openAnalyze(intent: AnalyzeIntent? = nil) {
        selectedTab = .analyze
        pendingAnalyzeIntent = intent
    }

    func open(_ deepLink: BeforeBuyDeepLink) {
        switch deepLink {
        case .home, .upcoming:
            selectedTab = .home
        case .analyze:
            openAnalyze()
        case .history, .subscriptions, .returns, .trials:
            selectedTab = .history
        case .purchase(let id):
            selectedTab = .home
            pendingPurchaseID = id
        }
    }
}
