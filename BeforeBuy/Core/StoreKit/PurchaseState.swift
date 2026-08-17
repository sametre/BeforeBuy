import Foundation

enum PurchaseState: Equatable {
    case idle
    case loadingProducts
    case purchasing
    case purchased
    case pending
    case cancelled
    case restoring
    case restored
    case nothingToRestore
    case failed(PurchaseError)

    var isBusy: Bool {
        self == .loadingProducts || self == .purchasing || self == .restoring
    }
}

enum SubscriptionState: Equatable, Sendable {
    case free
    case yearly
    case lifetime

    var isPro: Bool { self != .free }
}

enum PurchaseError: LocalizedError, Equatable {
    case productsUnavailable
    case verificationFailed
    case purchaseFailed
    case restoreFailed

    var errorDescription: String? {
        switch self {
        case .productsUnavailable: String(localized: "Unable to load plans. Please try again.")
        case .verificationFailed: String(localized: "We couldn't verify this purchase.")
        case .purchaseFailed: String(localized: "Purchase couldn't be completed. Please try again.")
        case .restoreFailed: String(localized: "Could not restore purchases. Please try again.")
        }
    }
}
