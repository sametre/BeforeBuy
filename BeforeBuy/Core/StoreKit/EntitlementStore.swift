import Observation

@MainActor
@Observable
final class EntitlementStore {
    private(set) var subscriptionState: SubscriptionState = .free

    var isPro: Bool { subscriptionState.isPro }

    func canAccess(_ feature: ProFeature) -> Bool {
        subscriptionState.isPro
    }

    func update(_ state: SubscriptionState) {
        subscriptionState = state
    }
}
