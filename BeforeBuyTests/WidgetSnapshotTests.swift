import Foundation
import Testing
@testable import BeforeBuy

struct WidgetSnapshotTests {
    private let now = Date(timeIntervalSince1970: 1_787_184_000)

    @Test func deepLinksValidateSchemeAndPurchaseIDs() {
        let id = UUID()
        #expect(BeforeBuyDeepLink(url: BeforeBuyDeepLink.purchase(id).url) == .purchase(id))
        #expect(BeforeBuyDeepLink(url: URL(string: "https://example.com/purchase/\(id)")!) == nil)
        #expect(BeforeBuyDeepLink(url: URL(string: "beforebuy://purchase/not-a-uuid")!) == nil)
    }

    @Test func widgetStoreFallsBackSafelyWhenSnapshotIsMissing() {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let snapshot = WidgetDataStore(containerURL: directory).load()
        #expect(snapshot.upcoming.isEmpty)
        #expect(snapshot.privacyLevel == .reduced)
    }

    @Test func deadlineDaysUseCalendarBoundaries() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Istanbul")!
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: now)!
        let item = WidgetDeadlineSnapshot(id: UUID(), purchaseID: UUID(), merchant: nil, productName: nil, amount: nil, currencyCode: nil, date: tomorrow, type: .renewal)
        #expect(item.daysRemaining(from: now, calendar: calendar) == 1)
    }

    @Test func filtersRespectContentAndPeriod() {
        let trial = WidgetDeadlineSnapshot(id: UUID(), purchaseID: UUID(), merchant: "Canva", productName: nil, amount: nil, currencyCode: nil, date: now.addingTimeInterval(86_400), type: .trial)
        let renewal = WidgetDeadlineSnapshot(id: UUID(), purchaseID: UUID(), merchant: "Adobe", productName: nil, amount: nil, currencyCode: nil, date: now.addingTimeInterval(20 * 86_400), type: .renewal)
        let snapshot = WidgetSnapshot(generatedAt: now, upcoming: [trial, renewal], considering: [], recurringTotals: ["TRY": 499, "USD": 10], privacyLevel: .minimal)
        #expect(snapshot.filtered(content: .trials, period: .sevenDays, now: now).map(\.id) == [trial.id])
        #expect(snapshot.recurringTotals.count == 2)
    }
}
