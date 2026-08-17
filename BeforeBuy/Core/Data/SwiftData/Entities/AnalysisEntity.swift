import Foundation
import SwiftData

@Model
final class AnalysisEntity {
    @Attribute(.unique) var id: UUID
    var merchant: String?
    var productName: String?
    var detectedPriceAmount: Decimal?
    var detectedPriceCurrencyCode: String?
    var recurringPriceAmount: Decimal?
    var recurringPriceCurrencyCode: String?
    var billingCycleRawValue: String?
    var trialEndDate: Date?
    var renewalDate: Date?
    var returnDeadline: Date?
    var shippingCostAmount: Decimal?
    var shippingCostCurrencyCode: String?
    var isRecurring: Bool
    var automaticRenewal: Bool
    var warningRawValues: [String]
    var confidenceScore: Double
    var analyzerRawValue: String

    init(
        id: UUID = UUID(),
        merchant: String? = nil,
        productName: String? = nil,
        detectedPriceAmount: Decimal? = nil,
        detectedPriceCurrencyCode: String? = nil,
        recurringPriceAmount: Decimal? = nil,
        recurringPriceCurrencyCode: String? = nil,
        billingCycleRawValue: String? = nil,
        trialEndDate: Date? = nil,
        renewalDate: Date? = nil,
        returnDeadline: Date? = nil,
        shippingCostAmount: Decimal? = nil,
        shippingCostCurrencyCode: String? = nil,
        isRecurring: Bool = false,
        automaticRenewal: Bool = false,
        warningRawValues: [String] = [],
        confidenceScore: Double = 0,
        analyzerRawValue: String = AnalyzerType.parser.rawValue
    ) {
        self.id = id
        self.merchant = merchant
        self.productName = productName
        self.detectedPriceAmount = detectedPriceAmount
        self.detectedPriceCurrencyCode = detectedPriceCurrencyCode
        self.recurringPriceAmount = recurringPriceAmount
        self.recurringPriceCurrencyCode = recurringPriceCurrencyCode
        self.billingCycleRawValue = billingCycleRawValue
        self.trialEndDate = trialEndDate
        self.renewalDate = renewalDate
        self.returnDeadline = returnDeadline
        self.shippingCostAmount = shippingCostAmount
        self.shippingCostCurrencyCode = shippingCostCurrencyCode
        self.isRecurring = isRecurring
        self.automaticRenewal = automaticRenewal
        self.warningRawValues = warningRawValues
        self.confidenceScore = confidenceScore
        self.analyzerRawValue = analyzerRawValue
    }
}
