import Observation
import StoreKit

@MainActor
@Observable
final class PurchaseManager {
    private let service: any StoreKitServing
    let entitlements: EntitlementStore
    // Task.cancel() is safe from any context, so this can stay accessible
    // from `deinit`, which always runs nonisolated even on a @MainActor class.
    nonisolated(unsafe) private var transactionListener: Task<Void, Never>?

    private(set) var products: [StoreProduct] = []
    private(set) var state: PurchaseState = .idle

    var isPro: Bool { entitlements.isPro }

    init(
        service: any StoreKitServing = StoreKitService(),
        entitlements: EntitlementStore? = nil
    ) {
        self.service = service
        self.entitlements = entitlements ?? EntitlementStore()
    }

    deinit { transactionListener?.cancel() }

    func start() async {
        startTransactionListenerIfNeeded()
        await refreshEntitlements()
        await loadProducts()
    }

    func loadProducts() async {
        state = .loadingProducts
        do {
            products = try await service.products()
            state = products.isEmpty ? .failed(.productsUnavailable) : .idle
        } catch {
            state = .failed(.productsUnavailable)
        }
    }

    func purchase(_ product: StoreProduct) async {
        state = .purchasing
        do {
            switch try await service.purchase(product) {
            case .purchased:
                await refreshEntitlements()
                state = .purchased
            case .pending:
                state = .pending
            case .cancelled:
                state = .cancelled
            }
        } catch let error as PurchaseError {
            state = .failed(error)
        } catch {
            state = .failed(.purchaseFailed)
        }
    }

    func restorePurchases() async {
        state = .restoring
        do {
            try await service.sync()
            await refreshEntitlements()
            state = isPro ? .restored : .nothingToRestore
        } catch {
            state = .failed(.restoreFailed)
        }
    }

    func refreshEntitlements() async {
        entitlements.update(await service.currentEntitlementState())
    }

    func resetTransientState() {
        guard !state.isBusy else { return }
        state = .idle
    }

    private func startTransactionListenerIfNeeded() {
        guard transactionListener == nil else { return }
        transactionListener = Task { [weak self] in
            for await result in Transaction.updates {
                guard !Task.isCancelled else { return }
                guard let transaction = try? StoreKitService.verified(result) else { continue }
                await transaction.finish()
                await self?.refreshEntitlements()
            }
        }
    }
}
