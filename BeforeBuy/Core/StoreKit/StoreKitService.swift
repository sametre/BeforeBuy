import StoreKit

enum StoreKitPurchaseOutcome: Sendable {
    case purchased
    case pending
    case cancelled
}

protocol StoreKitServing: Sendable {
    func products() async throws -> [StoreProduct]
    func purchase(_ product: StoreProduct) async throws -> StoreKitPurchaseOutcome
    func currentEntitlementState() async -> SubscriptionState
    func sync() async throws
}

struct StoreKitService: StoreKitServing {
    func products() async throws -> [StoreProduct] {
        try await Product.products(for: BBProductID.all)
            .compactMap(StoreProduct.init)
            .sorted { $0.kind == .yearly && $1.kind == .lifetime }
    }

    func purchase(_ product: StoreProduct) async throws -> StoreKitPurchaseOutcome {
        switch try await product.product.purchase() {
        case .success(let result):
            let transaction = try Self.verified(result)
            await transaction.finish()
            return .purchased
        case .pending:
            return .pending
        case .userCancelled:
            return .cancelled
        @unknown default:
            throw PurchaseError.purchaseFailed
        }
    }

    func currentEntitlementState() async -> SubscriptionState {
        var hasYearly = false
        for await result in Transaction.currentEntitlements {
            guard let transaction = try? Self.verified(result),
                  transaction.revocationDate == nil,
                  transaction.expirationDate == nil || transaction.expirationDate! > Date()
            else { continue }
            if transaction.productID == BBProductID.proLifetime { return .lifetime }
            if transaction.productID == BBProductID.proYearly { hasYearly = true }
        }
        return hasYearly ? .yearly : .free
    }

    func sync() async throws {
        try await AppStore.sync()
    }

    static func verified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .verified(let value): value
        case .unverified: throw PurchaseError.verificationFailed
        }
    }
}
