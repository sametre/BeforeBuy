import Foundation

nonisolated enum WidgetPurchaseStatus: String, Codable, Sendable {
    case considering, purchased, ignored, returned, cancelled, expired
}

nonisolated enum WidgetDeadlineType: String, Codable, Sendable {
    case trial, renewal, returnWindow

    var priority: Int {
        switch self {
        case .returnWindow: 0
        case .trial: 1
        case .renewal: 2
        }
    }
}

nonisolated struct WidgetPurchaseSnapshot: Codable, Identifiable, Hashable, Sendable {
    let id: UUID
    let merchant: String?
    let productName: String?
    let amount: Decimal?
    let currencyCode: String?
    let status: WidgetPurchaseStatus
    let createdAt: Date
    let nextDeadline: Date?
    let deadlineType: WidgetDeadlineType?
}

nonisolated struct WidgetDeadlineSnapshot: Codable, Identifiable, Hashable, Sendable {
    let id: UUID
    let purchaseID: UUID
    let merchant: String?
    let productName: String?
    let amount: Decimal?
    let currencyCode: String?
    let date: Date
    let type: WidgetDeadlineType

    func daysRemaining(from date: Date, calendar: Calendar = .current) -> Int {
        calendar.dateComponents(
            [.day],
            from: calendar.startOfDay(for: date),
            to: calendar.startOfDay(for: self.date)
        ).day ?? 0
    }
}

nonisolated struct WidgetSnapshot: Codable, Sendable {
    let generatedAt: Date
    let upcoming: [WidgetDeadlineSnapshot]
    let considering: [WidgetPurchaseSnapshot]
    let recurringTotals: [String: Decimal]
    let privacyLevel: WidgetPrivacyLevel

    static let empty = WidgetSnapshot(
        generatedAt: .distantPast,
        upcoming: [],
        considering: [],
        recurringTotals: [:],
        privacyLevel: .reduced
    )

    func filtered(content: WidgetContentFilter, period: WidgetPeriod, now: Date = Date(), calendar: Calendar = .current) -> [WidgetDeadlineSnapshot] {
        let end: Date = switch period {
        case .sevenDays: calendar.date(byAdding: .day, value: 7, to: now) ?? now
        case .thirtyDays: calendar.date(byAdding: .day, value: 30, to: now) ?? now
        case .thisMonth: calendar.dateInterval(of: .month, for: now)?.end ?? now
        }
        return upcoming.filter { item in
            let matchesContent = switch content {
            case .all: true
            case .renewals: item.type == .renewal
            case .trials: item.type == .trial
            case .returns: item.type == .returnWindow
            case .considering: false
            }
            return item.date < end && matchesContent
        }
    }
}
