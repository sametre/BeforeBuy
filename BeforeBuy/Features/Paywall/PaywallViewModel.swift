import Foundation
import Observation

@MainActor
@Observable
final class PaywallViewModel {
    let purchaseManager: PurchaseManager
    var selectedProductID = BBProductID.proYearly

    init(purchaseManager: PurchaseManager) {
        self.purchaseManager = purchaseManager
    }

    var selectedProduct: StoreProduct? {
        purchaseManager.products.first { $0.id == selectedProductID } ?? purchaseManager.products.first
    }

    var purchaseButtonTitle: String {
        selectedProduct?.kind == .lifetime ? String(localized: "Unlock Lifetime") : String(localized: "Continue with Yearly")
    }

    func purchase() async {
        guard let selectedProduct else { return }
        await purchaseManager.purchase(selectedProduct)
    }
}
