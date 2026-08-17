import Foundation

enum AnalysisConfidence: String, Codable, CaseIterable, Sendable {
    case high
    case reviewRecommended
    case needsConfirmation

    init(score: Double) {
        switch score {
        case 0.85...:
            self = .high
        case 0.60..<0.85:
            self = .reviewRecommended
        default:
            self = .needsConfirmation
        }
    }
}
