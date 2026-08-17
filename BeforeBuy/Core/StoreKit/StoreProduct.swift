import StoreKit

struct StoreProduct: Identifiable, Sendable {
    enum Kind: Sendable {
        case yearly
        case lifetime
    }

    let product: Product
    let kind: Kind

    var id: String { product.id }
    var displayName: String { product.displayName }
    var description: String { product.description }
    var displayPrice: String { product.displayPrice }

    init?(product: Product) {
        guard let kind = switch product.id {
        case BBProductID.proYearly: Kind.yearly
        case BBProductID.proLifetime: Kind.lifetime
        default: nil
        } else { return nil }
        self.product = product
        self.kind = kind
    }
}
