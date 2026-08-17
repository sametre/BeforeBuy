import SwiftUI
import Observation

enum AnalyzeStage: Equatable {
    case landing
    case preview
    case analyzing
    case result
}

@MainActor
@Observable
final class AnalyzeFlowViewModel {
    private let purchaseRepository: PurchaseRepository
    private let analyzer: PurchaseScreenshotAnalyzing

    var stage: AnalyzeStage = .landing
    var selectedImage: UIImage?
    var pipelineSteps: [AnalysisPipelineStep]
    var analysis: PurchaseAnalysis?
    var errorMessage: String?
    var isSaving = false

    init(
        purchaseRepository: PurchaseRepository,
        analyzer: PurchaseScreenshotAnalyzing? = nil
    ) {
        self.purchaseRepository = purchaseRepository
        self.analyzer = analyzer ?? PlaceholderPurchaseAnalyzer()
        self.pipelineSteps = AnalysisPipelineStep.Kind.allCases.map { .init(kind: $0, state: .pending) }
    }

    func selectImage(_ image: UIImage) {
        selectedImage = image
        errorMessage = nil
        withAnimation(BBMotion.standard) { stage = .preview }
    }

    func reset() {
        withAnimation(BBMotion.standard) {
            stage = .landing
            selectedImage = nil
            analysis = nil
            errorMessage = nil
            pipelineSteps = AnalysisPipelineStep.Kind.allCases.map { .init(kind: $0, state: .pending) }
        }
    }

    func startAnalysis() {
        guard let selectedImage else { return }

        for index in pipelineSteps.indices where pipelineSteps[index].kind == .importScreenshot {
            pipelineSteps[index].state = .done
        }
        withAnimation(BBMotion.standard) { stage = .analyzing }

        Task {
            do {
                let result = try await analyzer.analyze(image: selectedImage) { [weak self] step in
                    self?.markStep(step)
                }
                analysis = result
                withAnimation(BBMotion.standard) { stage = .result }
            } catch {
                errorMessage = error.localizedDescription
                withAnimation(BBMotion.standard) { stage = .preview }
            }
        }
    }

    private func markStep(_ kind: AnalysisPipelineStep.Kind) {
        guard let index = pipelineSteps.firstIndex(where: { $0.kind == kind }) else { return }
        withAnimation(BBMotion.gentle) {
            for i in pipelineSteps.indices where i < index {
                pipelineSteps[i].state = .done
            }
            pipelineSteps[index].state = .active
        }
    }

    func updateAnalysis(_ updated: PurchaseAnalysis) {
        analysis = updated
    }

    @discardableResult
    func save(status: PurchaseStatus) async -> Bool {
        guard let analysis else { return false }
        isSaving = true
        defer { isSaving = false }

        let purchase = Purchase(
            merchant: analysis.merchant,
            productName: analysis.productName,
            price: analysis.primaryPrice,
            shippingCost: analysis.shippingCost,
            status: status,
            isRecurring: analysis.isRecurring,
            billingCycle: analysis.billingCycle,
            trialEndDate: analysis.trialEndDate,
            renewalDate: analysis.renewalDate,
            returnDeadline: analysis.returnDeadline,
            purchaseDate: status == .purchased ? Date() : nil,
            analysis: analysis
        )

        do {
            try await purchaseRepository.save(purchase)
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }
}
