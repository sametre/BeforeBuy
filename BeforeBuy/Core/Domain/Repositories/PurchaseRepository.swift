import Foundation

enum PersistenceError: LocalizedError, Sendable {
    case notFound
    case saveFailed
    case fetchFailed
    case deleteFailed

    var errorDescription: String? {
        switch self {
        case .notFound:
            String(localized: "Purchase could not be found.")
        case .saveFailed:
            String(localized: "Purchase could not be saved.")
        case .fetchFailed:
            String(localized: "Purchases could not be loaded.")
        case .deleteFailed:
            String(localized: "Purchase could not be deleted.")
        }
    }
}

@MainActor
protocol PurchaseRepository: AnyObject {
    func fetchAll() async throws -> [Purchase]
    func fetch(id: UUID) async throws -> Purchase?
    func save(_ purchase: Purchase) async throws
    func delete(id: UUID) async throws
    func fetch(status: PurchaseStatus) async throws -> [Purchase]
    func fetchUpcomingDeadlines(from date: Date) async throws -> [Purchase]
}
