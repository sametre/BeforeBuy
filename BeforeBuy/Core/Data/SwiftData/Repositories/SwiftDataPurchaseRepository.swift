import Foundation
import SwiftData

@MainActor
final class SwiftDataPurchaseRepository: PurchaseRepository {
    private let context: ModelContext
    private let widgetSyncService: WidgetSyncService

    init(context: ModelContext) {
        self.context = context
        self.widgetSyncService = WidgetSyncService()
    }

    func fetchAll() async throws -> [Purchase] {
        var descriptor = FetchDescriptor<PurchaseEntity>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        descriptor.includePendingChanges = true
        do {
            return try context.fetch(descriptor).map(PurchaseMapper.domain(from:))
        } catch {
            throw PersistenceError.fetchFailed
        }
    }

    func fetch(id: UUID) async throws -> Purchase? {
        do {
            return try fetchEntity(id: id).map(PurchaseMapper.domain(from:))
        } catch {
            throw PersistenceError.fetchFailed
        }
    }

    func save(_ purchase: Purchase) async throws {
        do {
            if let existing = try fetchEntity(id: purchase.id) {
                PurchaseMapper.apply(purchase, to: existing)
            } else {
                context.insert(PurchaseMapper.entity(from: purchase))
            }
            try context.save()
            synchronizeWidgets()
        } catch {
            throw PersistenceError.saveFailed
        }
    }

    func delete(id: UUID) async throws {
        do {
            guard let entity = try fetchEntity(id: id) else {
                throw PersistenceError.notFound
            }
            context.delete(entity)
            try context.save()
            synchronizeWidgets()
        } catch let error as PersistenceError {
            throw error
        } catch {
            throw PersistenceError.deleteFailed
        }
    }

    func fetch(status: PurchaseStatus) async throws -> [Purchase] {
        let rawValue = status.rawValue
        var descriptor = FetchDescriptor<PurchaseEntity>(
            predicate: #Predicate { $0.statusRawValue == rawValue },
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        descriptor.includePendingChanges = true
        do {
            return try context.fetch(descriptor).map(PurchaseMapper.domain(from:))
        } catch {
            throw PersistenceError.fetchFailed
        }
    }

    func fetchUpcomingDeadlines(from date: Date) async throws -> [Purchase] {
        let purchases = try await fetchAll()
        return purchases
            .filter { purchase in
                [purchase.trialEndDate, purchase.renewalDate, purchase.returnDeadline]
                    .compactMap { $0 }
                    .contains { $0 >= date }
            }
            .sorted { lhs, rhs in
                lhs.nextDeadline ?? .distantFuture < rhs.nextDeadline ?? .distantFuture
            }
    }

    private func fetchEntity(id: UUID) throws -> PurchaseEntity? {
        var descriptor = FetchDescriptor<PurchaseEntity>(
            predicate: #Predicate { $0.id == id }
        )
        descriptor.fetchLimit = 1
        descriptor.includePendingChanges = true
        return try context.fetch(descriptor).first
    }

    private func synchronizeWidgets() {
        let descriptor = FetchDescriptor<PurchaseEntity>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
        guard let purchases = try? context.fetch(descriptor).map(PurchaseMapper.domain(from:)) else { return }
        widgetSyncService.synchronize(purchases: purchases)
    }
}

private extension Purchase {
    var nextDeadline: Date? {
        [trialEndDate, renewalDate, returnDeadline]
            .compactMap { $0 }
            .filter { $0 >= Date() }
            .min()
    }
}
