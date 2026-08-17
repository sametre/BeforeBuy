import StoreKit
import Testing
@testable import BeforeBuy

private struct StubStoreKitService: StoreKitServing {
    var entitlement: SubscriptionState = .free
    var shouldFailProducts = false
    var shouldFailRestore = false

    func products() async throws -> [StoreProduct] {
        if shouldFailProducts { throw PurchaseError.productsUnavailable }
        return []
    }

    func purchase(_ product: StoreProduct) async throws -> StoreKitPurchaseOutcome { .cancelled }
    func currentEntitlementState() async -> SubscriptionState { entitlement }

    func sync() async throws {
        if shouldFailRestore { throw PurchaseError.restoreFailed }
    }
}

@MainActor
struct PurchaseManagerTests {
    @Test func productIdentifiersAreCentralized() {
        #expect(BBProductID.all == ["com.beforebuy.pro.yearly", "com.beforebuy.pro.lifetime"])
    }

    @Test func entitlementRefreshSupportsYearlyAndLifetime() async {
        let yearly = PurchaseManager(service: StubStoreKitService(entitlement: .yearly))
        await yearly.refreshEntitlements()
        #expect(yearly.entitlements.subscriptionState == .yearly)
        #expect(yearly.entitlements.canAccess(.advancedInsights))

        let lifetime = PurchaseManager(service: StubStoreKitService(entitlement: .lifetime))
        await lifetime.refreshEntitlements()
        #expect(lifetime.entitlements.subscriptionState == .lifetime)
    }

    @Test func expiredOrRevokedEntitlementResolvesToFree() async {
        let manager = PurchaseManager(service: StubStoreKitService(entitlement: .free))
        await manager.refreshEntitlements()
        #expect(!manager.isPro)
        #expect(!manager.entitlements.canAccess(.unlimitedAnalysis))
    }

    @Test func restoreReportsFoundAndNothingFound() async {
        let found = PurchaseManager(service: StubStoreKitService(entitlement: .lifetime))
        await found.restorePurchases()
        #expect(found.state == .restored)

        let empty = PurchaseManager(service: StubStoreKitService(entitlement: .free))
        await empty.restorePurchases()
        #expect(empty.state == .nothingToRestore)
    }

    @Test func userFacingStatesCoverPendingCancellationAndFailure() {
        #expect(PurchaseState.pending != .purchased)
        #expect(PurchaseState.cancelled != .failed(.purchaseFailed))
        #expect(PurchaseError.restoreFailed.localizedDescription == "Could not restore purchases. Please try again.")
    }
}
