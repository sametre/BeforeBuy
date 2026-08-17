import Foundation

extension PurchaseAnalysis {
    /// The price that should headline the result screen: the recurring
    /// amount for subscriptions, otherwise the one-time detected price.
    var primaryPrice: Money? {
        isRecurring ? (recurringPrice ?? detectedPrice) : detectedPrice
    }

    /// Projected cost if this subscription is kept for a full year.
    var yearlyCost: Money? {
        guard isRecurring, let price = primaryPrice else { return nil }
        let multiplier: Decimal
        switch billingCycle ?? .monthly {
        case .weekly: multiplier = 52
        case .monthly: multiplier = 12
        case .yearly: multiplier = 1
        case .oneTime, .unknown: return nil
        }
        return Money(amount: price.amount * multiplier, currencyCode: price.currencyCode)
    }
}
