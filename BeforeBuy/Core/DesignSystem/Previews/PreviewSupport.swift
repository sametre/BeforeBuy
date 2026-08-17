import Foundation

#if DEBUG
@MainActor
enum PreviewData {
    static let adobe = Purchase(
        merchant: "Adobe",
        productName: "Creative Cloud",
        price: Money(amount: 478, currencyCode: "TRY"),
        status: .considering,
        isRecurring: true,
        billingCycle: .monthly,
        renewalDate: Calendar.current.date(byAdding: .day, value: 1, to: Date())
    )

    static let netflix = Purchase(
        merchant: "Netflix",
        productName: "Premium Plan",
        price: Money(amount: 219, currencyCode: "TRY"),
        status: .considering,
        isRecurring: true,
        billingCycle: .monthly,
        trialEndDate: Calendar.current.date(byAdding: .day, value: 5, to: Date())
    )

    static let nike = Purchase(
        merchant: "Nike",
        productName: "Air Max",
        price: Money(amount: 4999, currencyCode: "TRY"),
        status: .considering
    )

    static let airpods = Purchase(
        merchant: "Apple",
        productName: "AirPods Pro",
        price: Money(amount: 10999, currencyCode: "TRY"),
        status: .purchased,
        purchaseDate: Calendar.current.date(byAdding: .day, value: -2, to: Date())
    )

    static let all = [adobe, netflix, nike, airpods]

    static let sampleAnalysis = PurchaseAnalysis(
        merchant: "Adobe",
        productName: "Creative Cloud",
        detectedPrice: Money(amount: 478, currencyCode: "TRY"),
        recurringPrice: Money(amount: 478, currencyCode: "TRY"),
        billingCycle: .monthly,
        renewalDate: Calendar.current.date(byAdding: .day, value: 27, to: Date()),
        isRecurring: true,
        automaticRenewal: true,
        warnings: [.automaticRenewal, .lowConfidence],
        confidenceScore: 0.72,
        analyzer: .heuristic
    )
}

@MainActor
final class MockPurchaseRepository: PurchaseRepository {
    var purchases: [Purchase]

    init(purchases: [Purchase]? = nil) {
        self.purchases = purchases ?? PreviewData.all
    }

    func fetchAll() async throws -> [Purchase] { purchases }

    func fetch(id: UUID) async throws -> Purchase? {
        purchases.first { $0.id == id }
    }

    func save(_ purchase: Purchase) async throws {
        if let index = purchases.firstIndex(where: { $0.id == purchase.id }) {
            purchases[index] = purchase
        } else {
            purchases.append(purchase)
        }
    }

    func delete(id: UUID) async throws {
        purchases.removeAll { $0.id == id }
    }

    func fetch(status: PurchaseStatus) async throws -> [Purchase] {
        purchases.filter { $0.status == status }
    }

    func fetchUpcomingDeadlines(from date: Date) async throws -> [Purchase] {
        purchases.filter { purchase in
            [purchase.trialEndDate, purchase.renewalDate, purchase.returnDeadline]
                .compactMap { $0 }
                .contains { $0 >= date }
        }
    }
}
#endif
