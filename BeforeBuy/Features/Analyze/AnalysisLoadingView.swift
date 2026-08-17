import SwiftUI

struct AnalysisLoadingView: View {
    let image: UIImage
    let steps: [AnalysisPipelineStep]

    var body: some View {
        ScrollView {
            VStack(spacing: BBSpacing.xxl) {
                BBScanningView(image: image)
                    .padding(.top, BBSpacing.lg)

                Text("Analyzing purchase")
                    .font(BBTypography.title2)
                    .foregroundStyle(BBColor.textPrimary)

                VStack(alignment: .leading, spacing: BBSpacing.lg) {
                    ForEach(steps) { step in
                        BBLoadingStep(title: step.kind.label, state: loadingState(for: step.state))
                    }
                }
                .padding(.horizontal, BBSpacing.xxl)
            }
            .padding(.horizontal, BBSpacing.lg)
            .padding(.bottom, BBSpacing.xxxl)
        }
        .background(BBColor.background)
    }

    private func loadingState(for state: AnalysisPipelineStep.State) -> BBLoadingStep.State {
        switch state {
        case .pending: .pending
        case .active: .active
        case .done: .done
        }
    }
}

#Preview {
    AnalysisLoadingView(
        image: UIImage(systemName: "photo")!,
        steps: [
            .init(kind: .importScreenshot, state: .done),
            .init(kind: .readingText, state: .done),
            .init(kind: .findingPrices, state: .active),
            .init(kind: .checkingTerms, state: .pending),
            .init(kind: .findingDates, state: .pending),
            .init(kind: .preparingResult, state: .pending)
        ]
    )
}
