import Foundation

extension AnalysisWarning {
    var title: String {
        switch self {
        case .automaticRenewal: String(localized: "Automatic renewal")
        case .trialEnding: String(localized: "Trial ending soon")
        case .returnWindow: String(localized: "Return window closing")
        case .shippingCost: String(localized: "Shipping cost applies")
        case .lowConfidence: String(localized: "Double-check the details")
        case .possibleOCRMismatch: String(localized: "Some details may be off")
        }
    }

    var message: String {
        switch self {
        case .automaticRenewal: String(localized: "This subscription will continue until cancelled.")
        case .trialEnding: String(localized: "Your free trial is ending soon.")
        case .returnWindow: String(localized: "The return window for this purchase closes soon.")
        case .shippingCost: String(localized: "An extra shipping cost applies to this order.")
        case .lowConfidence: String(localized: "We had trouble reading some details from this screenshot.")
        case .possibleOCRMismatch: String(localized: "Some details may not exactly match the screenshot.")
        }
    }

    var severity: BBSeverity {
        switch self {
        case .automaticRenewal, .trialEnding, .returnWindow: .attention
        case .shippingCost, .lowConfidence, .possibleOCRMismatch: .warning
        }
    }
}
