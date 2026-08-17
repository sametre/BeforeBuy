import UIKit

/// Temporary local pipeline standing in until the real OCR / Foundation
/// Models analysis service is wired in. It reports the same named stages the
/// loading UI expects, so the UI does not need to change when the real
/// service replaces this one in `AnalyzeFlowViewModel`'s initializer.
struct PlaceholderPurchaseAnalyzer: PurchaseScreenshotAnalyzing {
    func analyze(
        image: UIImage,
        onStep: @escaping @MainActor (AnalysisPipelineStep.Kind) -> Void
    ) async throws -> PurchaseAnalysis {
        let steps: [AnalysisPipelineStep.Kind] = [
            .readingText, .findingPrices, .checkingTerms, .findingDates, .preparingResult
        ]
        for step in steps {
            await onStep(step)
            try await Task.sleep(for: .milliseconds(550))
        }

        let currencyCode = Locale.current.currency?.identifier ?? "USD"
        return PurchaseAnalysis(
            merchant: "Adobe",
            productName: "Creative Cloud",
            detectedPrice: Money(amount: 478, currencyCode: currencyCode),
            recurringPrice: Money(amount: 478, currencyCode: currencyCode),
            billingCycle: .monthly,
            renewalDate: Calendar.current.date(byAdding: .day, value: 27, to: Date()),
            isRecurring: true,
            automaticRenewal: true,
            warnings: [.automaticRenewal, .lowConfidence],
            confidenceScore: 0.72,
            analyzer: .heuristic
        )
    }
}
