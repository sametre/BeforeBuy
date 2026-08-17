import Foundation

extension PurchaseStatus {
    var displayName: String {
        switch self {
        case .considering: String(localized: "Considering")
        case .purchased: String(localized: "Purchased")
        case .ignored: String(localized: "Ignored")
        case .returned: String(localized: "Returned")
        case .cancelled: String(localized: "Cancelled")
        case .expired: String(localized: "Expired")
        }
    }
}
