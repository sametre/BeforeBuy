import SwiftUI
import PhotosUI

struct AnalyzeView: View {
    @Environment(AppRouter.self) private var router
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var viewModel: AnalyzeFlowViewModel
    @State private var photosPickerItem: PhotosPickerItem?
    @State private var showPhotosPicker = false
    @State private var showPasteLink = false
    @State private var linkText = ""
    @State private var showSavedOverlay = false

    init(purchaseRepository: PurchaseRepository) {
        _viewModel = State(initialValue: AnalyzeFlowViewModel(purchaseRepository: purchaseRepository))
    }

    var body: some View {
        VStack(spacing: 0) {
            if viewModel.stage != .landing {
                BBAppBar(title: navigationTitle, trailingIcon: "xmark", trailingAction: viewModel.reset)
            }

            Group {
                switch viewModel.stage {
                case .landing:
                    AnalyzeLandingView(
                        onPickScreenshot: { showPhotosPicker = true },
                        onPasteLink: { showPasteLink = true }
                    )
                case .preview:
                    if let image = viewModel.selectedImage {
                        ScreenshotPreviewView(
                            image: image,
                            onAnalyze: viewModel.startAnalysis,
                            onChangeImage: { showPhotosPicker = true }
                        )
                    }
                case .analyzing:
                    if let image = viewModel.selectedImage {
                        AnalysisLoadingView(image: image, steps: viewModel.pipelineSteps)
                    }
                case .result:
                    if let analysis = viewModel.analysis {
                        AnalysisResultView(
                            analysis: analysis,
                            isSaving: viewModel.isSaving,
                            onUpdate: viewModel.updateAnalysis,
                            onBought: { await handleSave(status: .purchased) },
                            onIgnore: { await handleSave(status: .ignored) }
                        )
                    }
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .overlay {
            if showSavedOverlay {
                savedOverlay
            }
        }
        .photosPicker(isPresented: $showPhotosPicker, selection: $photosPickerItem, matching: .screenshots)
        .onChange(of: photosPickerItem) { _, newItem in
            Task { await loadImage(newItem) }
        }
        .sheet(isPresented: $showPasteLink) {
            PasteLinkSheet(link: $linkText)
        }
        .sensoryFeedback(.selection, trigger: viewModel.stage)
        .sensoryFeedback(.success, trigger: showSavedOverlay)
        .onChange(of: router.pendingAnalyzeIntent) { _, intent in
            guard viewModel.stage == .landing else { return }
            switch intent {
            case .pickScreenshot: showPhotosPicker = true
            case .pasteLink: showPasteLink = true
            case nil: break
            }
            router.pendingAnalyzeIntent = nil
        }
    }

    private var savedOverlay: some View {
        VStack(spacing: BBSpacing.md) {
            ZStack {
                Circle().fill(BBColor.success).frame(width: 64, height: 64)
                Image(systemName: "checkmark")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(.white)
            }
            Text("Saved to BeforeBuy")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(BBColor.textPrimary)
        }
        .padding(BBSpacing.xxl)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: BBCornerRadius.large, style: .continuous))
        .shadow(color: .black.opacity(0.15), radius: 20, y: 10)
        .transition(.scale.combined(with: .opacity))
    }

    private var navigationTitle: String {
        switch viewModel.stage {
        case .landing: ""
        case .preview: String(localized: "Analyze Purchase")
        case .analyzing: String(localized: "Analyzing")
        case .result: String(localized: "Result")
        }
    }

    private func loadImage(_ item: PhotosPickerItem?) async {
        guard let item,
              let data = try? await item.loadTransferable(type: Data.self),
              let image = UIImage(data: data) else { return }
        viewModel.selectImage(image)
        photosPickerItem = nil
    }

    private func handleSave(status: PurchaseStatus) async {
        let success = await viewModel.save(status: status)
        if success && status == .purchased {
            await presentSavedOverlay()
        }
        viewModel.reset()
    }

    private func presentSavedOverlay() async {
        if reduceMotion {
            showSavedOverlay = true
        } else {
            withAnimation(BBMotion.standard) { showSavedOverlay = true }
        }
        try? await Task.sleep(for: .milliseconds(1100))
        if reduceMotion {
            showSavedOverlay = false
        } else {
            withAnimation(BBMotion.standard) { showSavedOverlay = false }
        }
    }
}
