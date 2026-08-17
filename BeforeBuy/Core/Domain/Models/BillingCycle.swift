import Foundation

enum BillingCycle: String, Codable, CaseIterable, Sendable {
    case weekly
    case monthly
    case yearly
    case oneTime
    case unknown
}
