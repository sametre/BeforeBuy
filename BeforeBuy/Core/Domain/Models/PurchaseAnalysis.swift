import Foundation

enum AnalyzerType: String, Codable, Sendable {
    case foundationModels
    case heuristic
    case parser
}

struct PurchaseAnalysis: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    var merchant: String?
    var productName: String?
    var detectedPrice: Money?
    var recurringPrice: Money?
    var billingCycle: BillingCycle?
    var trialEndDate: Date?
    var renewalDate: Date?
    var returnDeadline: Date?
    var shippingCost: Money?
    var isRecurring: Bool
    var automaticRenewal: Bool
    var warnings: [AnalysisWarning]
    var confidenceScore: Double
    var analyzer: AnalyzerType

    var confidence: AnalysisConfidence {
        AnalysisConfidence(score: confidenceScore)
    }

    init(
        id: UUID = UUID(),
        merchant: String? = nil,
        productName: String? = nil,
        detectedPrice: Money? = nil,
        recurringPrice: Money? = nil,
        billingCycle: BillingCycle? = nil,
        trialEndDate: Date? = nil,
        renewalDate: Date? = nil,
        returnDeadline: Date? = nil,
        shippingCost: Money? = nil,
        isRecurring: Bool = false,
        automaticRenewal: Bool = false,
        warnings: [AnalysisWarning] = [],
        confidenceScore: Double = 0,
        analyzer: AnalyzerType = .parser
    ) {
        self.id = id
        self.merchant = merchant
        self.productName = productName
        self.detectedPrice = detectedPrice
        self.recurringPrice = recurringPrice
        self.billingCycle = billingCycle
        self.trialEndDate = trialEndDate
        self.renewalDate = renewalDate
        self.returnDeadline = returnDeadline
        self.shippingCost = shippingCost
        self.isRecurring = isRecurring
        self.automaticRenewal = automaticRenewal
        self.warnings = warnings
        self.confidenceScore = confidenceScore
        self.analyzer = analyzer
    }
}
