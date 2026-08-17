import Foundation

struct Purchase: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    var merchant: String?
    var productName: String?
    var price: Money?
    var originalPrice: Money?
    var shippingCost: Money?
    var status: PurchaseStatus
    var isRecurring: Bool
    var billingCycle: BillingCycle?
    var trialEndDate: Date?
    var renewalDate: Date?
    var returnDeadline: Date?
    var purchaseDate: Date?
    var sourceURL: URL?
    var createdAt: Date
    var analysis: PurchaseAnalysis?

    init(
        id: UUID = UUID(),
        merchant: String? = nil,
        productName: String? = nil,
        price: Money? = nil,
        originalPrice: Money? = nil,
        shippingCost: Money? = nil,
        status: PurchaseStatus = .considering,
        isRecurring: Bool = false,
        billingCycle: BillingCycle? = nil,
        trialEndDate: Date? = nil,
        renewalDate: Date? = nil,
        returnDeadline: Date? = nil,
        purchaseDate: Date? = nil,
        sourceURL: URL? = nil,
        createdAt: Date = Date(),
        analysis: PurchaseAnalysis? = nil
    ) {
        self.id = id
        self.merchant = merchant
        self.productName = productName
        self.price = price
        self.originalPrice = originalPrice
        self.shippingCost = shippingCost
        self.status = status
        self.isRecurring = isRecurring
        self.billingCycle = billingCycle
        self.trialEndDate = trialEndDate
        self.renewalDate = renewalDate
        self.returnDeadline = returnDeadline
        self.purchaseDate = purchaseDate
        self.sourceURL = sourceURL
        self.createdAt = createdAt
        self.analysis = analysis
    }
}
