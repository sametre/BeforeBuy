import Foundation
import Observation

enum HistoryFilter: String, CaseIterable, Identifiable {
    case all = "All"
    case considering = "Considering"
    case purchased = "Purchased"
    case subscriptions = "Subscriptions"
    case returned = "Returned"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .all: String(localized: "All")
        case .considering: String(localized: "Considering")
        case .purchased: String(localized: "Purchased")
        case .subscriptions: String(localized: "Subscriptions")
        case .returned: String(localized: "Returned")
        }
    }

    func matches(_ purchase: Purchase) -> Bool {
        switch self {
        case .all: true
        case .considering: purchase.status == .considering
        case .purchased: purchase.status == .purchased
        case .subscriptions: purchase.isRecurring
        case .returned: purchase.status == .returned
        }
    }
}

@MainActor
@Observable
final class HistoryViewModel {
    private let purchaseRepository: PurchaseRepository

    var purchases: [Purchase] = []
    var searchText: String = ""
    var selectedFilter: HistoryFilter = .all
    var errorMessage: String?
    var isLoading = false

    init(purchaseRepository: PurchaseRepository) {
        self.purchaseRepository = purchaseRepository
    }

    func load() async {
        isLoading = true
        defer { isLoading = false }
        do {
            purchases = try await purchaseRepository.fetchAll()
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    var filteredPurchases: [Purchase] {
        purchases
            .filter(selectedFilter.matches)
            .filter { purchase in
                guard !searchText.isEmpty else { return true }
                let haystack = [purchase.merchant, purchase.productName]
                    .compactMap { $0 }
                    .joined(separator: " ")
                    .lowercased()
                return haystack.contains(searchText.lowercased())
            }
    }
}
