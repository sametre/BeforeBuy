import Foundation
import SwiftData
import Testing
@testable import BeforeBuy

@MainActor
struct BeforeBuyTests {
    @Test func moneyUppercasesCurrencyCode() throws {
        let amount = try #require(Decimal(string: "499.90"))
        let money = Money(amount: amount, currencyCode: "try")

        #expect(money.currencyCode == "TRY")
        #expect(money.amount == amount)
    }

    @Test func repositorySavesAndFetchesPurchase() async throws {
        let container = try SwiftDataContainer.makeModelContainer(inMemory: true)
        let context = ModelContext(container)
        let repository = SwiftDataPurchaseRepository(context: context)
        let purchase = Purchase(
            merchant: "Adobe",
            productName: "Creative Cloud",
            price: Money(amount: Decimal(478), currencyCode: "TRY"),
            status: .considering,
            isRecurring: true,
            billingCycle: .monthly,
            renewalDate: Date(timeIntervalSince1970: 1_787_184_000),
            analysis: PurchaseAnalysis(
                merchant: "Adobe",
                productName: "Creative Cloud",
                detectedPrice: Money(amount: Decimal(478), currencyCode: "TRY"),
                isRecurring: true,
                automaticRenewal: true,
                warnings: [.automaticRenewal],
                confidenceScore: 0.9,
                analyzer: .parser
            )
        )

        try await repository.save(purchase)

        let fetched = try await repository.fetch(id: purchase.id)
        #expect(fetched?.merchant == "Adobe")
        #expect(fetched?.price == Money(amount: Decimal(478), currencyCode: "TRY"))
        #expect(fetched?.billingCycle == .monthly)
        #expect(fetched?.analysis?.warnings == [.automaticRenewal])
    }

    @Test func repositoryFiltersUpcomingDeadlines() async throws {
        let container = try SwiftDataContainer.makeModelContainer(inMemory: true)
        let context = ModelContext(container)
        let repository = SwiftDataPurchaseRepository(context: context)
        let now = Date(timeIntervalSince1970: 1_787_184_000)
        let upcoming = Purchase(
            merchant: "Canva",
            status: .considering,
            isRecurring: true,
            renewalDate: now.addingTimeInterval(86400)
        )
        let expired = Purchase(
            merchant: "Old Trial",
            status: .expired,
            isRecurring: true,
            trialEndDate: now.addingTimeInterval(-86400)
        )

        try await repository.save(upcoming)
        try await repository.save(expired)

        let results = try await repository.fetchUpcomingDeadlines(from: now)
        #expect(results.map(\.merchant) == ["Canva"])
    }
}
