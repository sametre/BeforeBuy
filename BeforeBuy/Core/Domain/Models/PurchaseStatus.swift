import Foundation

enum PurchaseStatus: String, Codable, CaseIterable, Sendable {
    case considering
    case purchased
    case ignored
    case returned
    case cancelled
    case expired
}
