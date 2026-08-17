import Foundation

enum AnalysisMapper {
    static func domain(from entity: AnalysisEntity) -> PurchaseAnalysis {
        PurchaseAnalysis(
            id: entity.id,
            merchant: entity.merchant,
            productName: entity.productName,
            detectedPrice: money(amount: entity.detectedPriceAmount, currencyCode: entity.detectedPriceCurrencyCode),
            recurringPrice: money(amount: entity.recurringPriceAmount, currencyCode: entity.recurringPriceCurrencyCode),
            billingCycle: entity.billingCycleRawValue.flatMap(BillingCycle.init(rawValue:)),
            trialEndDate: entity.trialEndDate,
            renewalDate: entity.renewalDate,
            returnDeadline: entity.returnDeadline,
            shippingCost: money(amount: entity.shippingCostAmount, currencyCode: entity.shippingCostCurrencyCode),
            isRecurring: entity.isRecurring,
            automaticRenewal: entity.automaticRenewal,
            warnings: entity.warningRawValues.compactMap(AnalysisWarning.init(rawValue:)),
            confidenceScore: entity.confidenceScore,
            analyzer: AnalyzerType(rawValue: entity.analyzerRawValue) ?? .parser
        )
    }

    static func entity(from analysis: PurchaseAnalysis) -> AnalysisEntity {
        let entity = AnalysisEntity(id: analysis.id)
        apply(analysis, to: entity)
        return entity
    }

    static func apply(_ analysis: PurchaseAnalysis, to entity: AnalysisEntity) {
        entity.merchant = analysis.merchant
        entity.productName = analysis.productName
        entity.detectedPriceAmount = analysis.detectedPrice?.amount
        entity.detectedPriceCurrencyCode = analysis.detectedPrice?.currencyCode
        entity.recurringPriceAmount = analysis.recurringPrice?.amount
        entity.recurringPriceCurrencyCode = analysis.recurringPrice?.currencyCode
        entity.billingCycleRawValue = analysis.billingCycle?.rawValue
        entity.trialEndDate = analysis.trialEndDate
        entity.renewalDate = analysis.renewalDate
        entity.returnDeadline = analysis.returnDeadline
        entity.shippingCostAmount = analysis.shippingCost?.amount
        entity.shippingCostCurrencyCode = analysis.shippingCost?.currencyCode
        entity.isRecurring = analysis.isRecurring
        entity.automaticRenewal = analysis.automaticRenewal
        entity.warningRawValues = analysis.warnings.map(\.rawValue)
        entity.confidenceScore = analysis.confidenceScore
        entity.analyzerRawValue = analysis.analyzer.rawValue
    }

    private static func money(amount: Decimal?, currencyCode: String?) -> Money? {
        guard let amount, let currencyCode else { return nil }
        return Money(amount: amount, currencyCode: currencyCode)
    }
}
