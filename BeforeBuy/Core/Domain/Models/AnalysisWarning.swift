import Foundation

enum AnalysisWarning: String, Codable, CaseIterable, Sendable {
    case automaticRenewal
    case trialEnding
    case returnWindow
    case shippingCost
    case lowConfidence
    case possibleOCRMismatch
}
