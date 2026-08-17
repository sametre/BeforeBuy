import Foundation

struct AnalysisPipelineStep: Identifiable, Equatable {
    enum Kind: CaseIterable {
        case importScreenshot
        case readingText
        case findingPrices
        case checkingTerms
        case findingDates
        case preparingResult

        var label: String {
            switch self {
            case .importScreenshot: String(localized: "Screenshot imported")
            case .readingText: String(localized: "Reading screenshot")
            case .findingPrices: String(localized: "Finding prices")
            case .checkingTerms: String(localized: "Checking payment terms")
            case .findingDates: String(localized: "Finding important dates")
            case .preparingResult: String(localized: "Preparing result")
            }
        }
    }

    enum State {
        case pending, active, done
    }

    let kind: Kind
    var state: State

    var id: Kind { kind }
}
