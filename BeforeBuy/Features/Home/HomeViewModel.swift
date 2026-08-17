import Foundation
import Observation

@MainActor
@Observable
final class HomeViewModel {
    let purchaseRepository: PurchaseRepository

    var purchases: [Purchase] = []
    var upcomingPurchases: [Purchase] = []
    var errorMessage: String?
    var isLoading = false

    init(purchaseRepository: PurchaseRepository) {
        self.purchaseRepository = purchaseRepository
    }

    func load() async {
        isLoading = true
        defer { isLoading = false }

        do {
            purchases = try await purchaseRepository.fetchAll()
            upcomingPurchases = try await purchaseRepository.fetchUpcomingDeadlines(from: Date())
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    var hasAnyData: Bool {
        !purchases.isEmpty
    }

    /// Deadlines landing within the next 30 days, used for the home hero.
    var upcomingWithin30Days: [Purchase] {
        let horizon = Calendar.current.date(byAdding: .day, value: 30, to: Date()) ?? Date()
        return upcomingPurchases.filter { purchase in
            guard let date = purchase.earliestUpcomingDeadline?.date else { return false }
            return date <= horizon
        }
    }

    /// Sum of upcoming prices sharing the most common currency. Mixed-currency
    /// items are excluded from the total rather than mis-summed.
    var upcomingTotal: Money? {
        let prices = upcomingWithin30Days.compactMap(\.price)
        guard let currencyCode = prices.first?.currencyCode else { return nil }
        let total = prices
            .filter { $0.currencyCode == currencyCode }
            .reduce(Decimal.zero) { $0 + $1.amount }
        return Money(amount: total, currencyCode: currencyCode)
    }

    var needsAttention: [Purchase] {
        upcomingPurchases.filter(\.needsAttentionSoon)
    }

    var considering: [Purchase] {
        purchases.filter { $0.status == .considering }
    }

    var recent: [Purchase] {
        Array(purchases.prefix(6))
    }

    /// The single soonest upcoming deadline, for the hero card's "Next" row.
    var nextUpcoming: Purchase? {
        upcomingWithin30Days.min { lhs, rhs in
            guard let l = lhs.earliestUpcomingDeadline?.date, let r = rhs.earliestUpcomingDeadline?.date else { return false }
            return l < r
        }
    }
}
