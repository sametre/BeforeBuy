import Foundation
import SwiftData

@Model
final class PurchaseEntity {
    @Attribute(.unique) var id: UUID
    var merchant: String?
    var productName: String?
    var priceAmount: Decimal?
    var priceCurrencyCode: String?
    var originalPriceAmount: Decimal?
    var originalPriceCurrencyCode: String?
    var shippingCostAmount: Decimal?
    var shippingCostCurrencyCode: String?
    var statusRawValue: String
    var isRecurring: Bool
    var billingCycleRawValue: String?
    var trialEndDate: Date?
    var renewalDate: Date?
    var returnDeadline: Date?
    var purchaseDate: Date?
    var sourceURLString: String?
    var createdAt: Date
    @Relationship(deleteRule: .cascade) var analysis: AnalysisEntity?

    init(
        id: UUID = UUID(),
        merchant: String? = nil,
        productName: String? = nil,
        priceAmount: Decimal? = nil,
        priceCurrencyCode: String? = nil,
        originalPriceAmount: Decimal? = nil,
        originalPriceCurrencyCode: String? = nil,
        shippingCostAmount: Decimal? = nil,
        shippingCostCurrencyCode: String? = nil,
        statusRawValue: String = PurchaseStatus.considering.rawValue,
        isRecurring: Bool = false,
        billingCycleRawValue: String? = nil,
        trialEndDate: Date? = nil,
        renewalDate: Date? = nil,
        returnDeadline: Date? = nil,
        purchaseDate: Date? = nil,
        sourceURLString: String? = nil,
        createdAt: Date = Date(),
        analysis: AnalysisEntity? = nil
    ) {
        self.id = id
        self.merchant = merchant
        self.productName = productName
        self.priceAmount = priceAmount
        self.priceCurrencyCode = priceCurrencyCode
        self.originalPriceAmount = originalPriceAmount
        self.originalPriceCurrencyCode = originalPriceCurrencyCode
        self.shippingCostAmount = shippingCostAmount
        self.shippingCostCurrencyCode = shippingCostCurrencyCode
        self.statusRawValue = statusRawValue
        self.isRecurring = isRecurring
        self.billingCycleRawValue = billingCycleRawValue
        self.trialEndDate = trialEndDate
        self.renewalDate = renewalDate
        self.returnDeadline = returnDeadline
        self.purchaseDate = purchaseDate
        self.sourceURLString = sourceURLString
        self.createdAt = createdAt
        self.analysis = analysis
    }
}
