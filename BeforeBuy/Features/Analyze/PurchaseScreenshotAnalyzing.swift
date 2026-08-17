import UIKit

/// Boundary the Analyze flow talks to for turning a screenshot into a
/// `PurchaseAnalysis`. Conform to this with the real OCR / Foundation Models
/// pipeline when it lands; `AnalyzeFlowViewModel` only depends on this
/// protocol, so swapping the implementation is a one-line change.
protocol PurchaseScreenshotAnalyzing: Sendable {
    func analyze(
        image: UIImage,
        onStep: @escaping @MainActor (AnalysisPipelineStep.Kind) -> Void
    ) async throws -> PurchaseAnalysis
}
