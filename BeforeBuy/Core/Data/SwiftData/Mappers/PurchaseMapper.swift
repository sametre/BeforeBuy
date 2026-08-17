import Foundation

enum PurchaseMapper {
    static func domain(from entity: PurchaseEntity) -> Purchase {
        Purchase(
            id: entity.id,
            merchant: entity.merchant,
            productName: entity.productName,
            price: money(amount: entity.priceAmount, currencyCode: entity.priceCurrencyCode),
            originalPrice: money(amount: entity.originalPriceAmount, currencyCode: entity.originalPriceCurrencyCode),
            shippingCost: money(amount: entity.shippingCostAmount, currencyCode: entity.shippingCostCurrencyCode),
            status: PurchaseStatus(rawValue: entity.statusRawValue) ?? .considering,
            isRecurring: entity.isRecurring,
            billingCycle: entity.billingCycleRawValue.flatMap(BillingCycle.init(rawValue:)),
            trialEndDate: entity.trialEndDate,
            renewalDate: entity.renewalDate,
            returnDeadline: entity.returnDeadline,
            purchaseDate: entity.purchaseDate,
            sourceURL: entity.sourceURLString.flatMap(URL.init(string:)),
            createdAt: entity.createdAt,
            analysis: entity.analysis.map(AnalysisMapper.domain(from:))
        )
    }

    static func entity(from purchase: Purchase) -> PurchaseEntity {
        let entity = PurchaseEntity(id: purchase.id)
        apply(purchase, to: entity)
        return entity
    }

    static func apply(_ purchase: Purchase, to entity: PurchaseEntity) {
        entity.merchant = purchase.merchant
        entity.productName = purchase.productName
        entity.priceAmount = purchase.price?.amount
        entity.priceCurrencyCode = purchase.price?.currencyCode
        entity.originalPriceAmount = purchase.originalPrice?.amount
        entity.originalPriceCurrencyCode = purchase.originalPrice?.currencyCode
        entity.shippingCostAmount = purchase.shippingCost?.amount
        entity.shippingCostCurrencyCode = purchase.shippingCost?.currencyCode
        entity.statusRawValue = purchase.status.rawValue
        entity.isRecurring = purchase.isRecurring
        entity.billingCycleRawValue = purchase.billingCycle?.rawValue
        entity.trialEndDate = purchase.trialEndDate
        entity.renewalDate = purchase.renewalDate
        entity.returnDeadline = purchase.returnDeadline
        entity.purchaseDate = purchase.purchaseDate
        entity.sourceURLString = purchase.sourceURL?.absoluteString
        entity.createdAt = purchase.createdAt

        if let analysis = purchase.analysis {
            if let existing = entity.analysis {
                AnalysisMapper.apply(analysis, to: existing)
            } else {
                entity.analysis = AnalysisMapper.entity(from: analysis)
            }
        } else {
            entity.analysis = nil
        }
    }

    private static func money(amount: Decimal?, currencyCode: String?) -> Money? {
        guard let amount, let currencyCode else { return nil }
        return Money(amount: amount, currencyCode: currencyCode)
    }
}
