import Foundation

extension BillingCycle {
    /// Compact suffix for use next to a price, e.g. "₺478 / mo".
    var shortLabel: String {
        switch self {
        case .weekly: String(localized: "wk")
        case .monthly: String(localized: "mo")
        case .yearly: String(localized: "yr")
        case .oneTime: ""
        case .unknown: ""
        }
    }

    var displayName: String {
        switch self {
        case .weekly: String(localized: "Weekly")
        case .monthly: String(localized: "Monthly")
        case .yearly: String(localized: "Yearly")
        case .oneTime: String(localized: "One-Time")
        case .unknown: String(localized: "Unknown")
        }
    }
}
