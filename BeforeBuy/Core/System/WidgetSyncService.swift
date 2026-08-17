import Foundation
import WidgetKit

@MainActor
struct WidgetSyncService {
    private let dataStore: WidgetDataStore
    private let defaults: UserDefaults?

    init(dataStore: WidgetDataStore = WidgetDataStore()) {
        self.dataStore = dataStore
        self.defaults = UserDefaults(suiteName: WidgetConstants.appGroupIdentifier)
    }

    func synchronize(purchases: [Purchase], now: Date = Date(), calendar: Calendar = .current) {
        let privacy = WidgetPrivacyLevel(rawValue: defaults?.string(forKey: "widgetPrivacyLevel") ?? "") ?? .reduced
        let deadlines = purchases.flatMap { deadlineSnapshots(for: $0, privacy: privacy) }
            .sorted { priority(of: $0, now: now, calendar: calendar) < priority(of: $1, now: now, calendar: calendar) }
        let considering = purchases
            .filter { $0.status == .considering }
            .sorted { $0.createdAt > $1.createdAt }
            .map { purchaseSnapshot(for: $0, privacy: privacy) }

        let recurringTotals = Dictionary(grouping: purchases.filter { $0.isRecurring && $0.status != .cancelled }, by: { $0.price?.currencyCode })
            .compactMapValues { items -> Decimal? in
                guard let code = items.first?.price?.currencyCode else { return nil }
                let compatible = items.compactMap { $0.price }.filter { $0.currencyCode == code }
                return compatible.reduce(Decimal.zero) { $0 + $1.amount }
            }
            .reduce(into: [String: Decimal]()) { result, pair in
                if let code = pair.key { result[code] = pair.value }
            }

        let snapshot = WidgetSnapshot(
            generatedAt: now,
            upcoming: deadlines,
            considering: considering,
            recurringTotals: recurringTotals,
            privacyLevel: privacy
        )
        try? dataStore.save(snapshot)
        WidgetCenter.shared.reloadTimelines(ofKind: WidgetConstants.upcomingKind)
        WidgetCenter.shared.reloadTimelines(ofKind: WidgetConstants.monthlyKind)
        WidgetCenter.shared.reloadTimelines(ofKind: WidgetConstants.trialKind)
        WidgetCenter.shared.reloadTimelines(ofKind: WidgetConstants.returnKind)
        WidgetCenter.shared.reloadTimelines(ofKind: WidgetConstants.consideringKind)
        WidgetCenter.shared.reloadTimelines(ofKind: WidgetConstants.smartKind)
        WidgetCenter.shared.reloadTimelines(ofKind: WidgetConstants.lockScreenKind)
    }

    private func deadlineSnapshots(for purchase: Purchase, privacy: WidgetPrivacyLevel) -> [WidgetDeadlineSnapshot] {
        [(purchase.trialEndDate, WidgetDeadlineType.trial),
         (purchase.returnDeadline, WidgetDeadlineType.returnWindow),
         (purchase.renewalDate, WidgetDeadlineType.renewal)]
            .compactMap { date, type in
                guard let date else { return nil }
                return WidgetDeadlineSnapshot(
                    id: UUID(), purchaseID: purchase.id,
                    merchant: privacy == .minimal ? nil : purchase.merchant,
                    productName: privacy == .full ? purchase.productName : nil,
                    amount: privacy == .full ? purchase.price?.amount : nil,
                    currencyCode: privacy == .full ? purchase.price?.currencyCode : nil,
                    date: date, type: type
                )
            }
    }

    private func purchaseSnapshot(for purchase: Purchase, privacy: WidgetPrivacyLevel) -> WidgetPurchaseSnapshot {
        WidgetPurchaseSnapshot(
            id: purchase.id,
            merchant: privacy == .minimal ? nil : purchase.merchant,
            productName: privacy == .full ? purchase.productName : nil,
            amount: privacy == .full ? purchase.price?.amount : nil,
            currencyCode: privacy == .full ? purchase.price?.currencyCode : nil,
            status: WidgetPurchaseStatus(rawValue: purchase.status.rawValue) ?? .considering,
            createdAt: purchase.createdAt,
            nextDeadline: nil,
            deadlineType: nil
        )
    }

    private func priority(of item: WidgetDeadlineSnapshot, now: Date, calendar: Calendar) -> (Int, Int, Date) {
        let days = item.daysRemaining(from: now, calendar: calendar)
        let proximity = days <= 0 ? 0 : days == 1 ? 1 : 2
        return (proximity, item.type.priority, item.date)
    }
}
