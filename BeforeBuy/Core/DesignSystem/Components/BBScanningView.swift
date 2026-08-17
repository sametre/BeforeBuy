import SwiftUI

/// Signature BeforeBuy scanning interaction: the imported screenshot with a
/// soft brand→AI scan line sweeping vertically. Static (no motion) when
/// Reduce Motion is enabled.
struct BBScanningView: View {
    let image: UIImage
    var frameHeight: CGFloat = 340

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var scanAtBottom = false

    var body: some View {
        ZStack {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(height: frameHeight)
                .frame(maxWidth: .infinity)
                .clipped()

            LinearGradient(
                colors: [.clear, BBColor.brand.opacity(0.9), BBColor.ai.opacity(0.9), .clear],
                startPoint: .leading, endPoint: .trailing
            )
            .frame(height: 2.5)
            .shadow(color: BBColor.ai.opacity(0.5), radius: 6)
            .offset(y: scanLineOffset)

            LinearGradient(colors: [.black.opacity(0.06), .clear, .black.opacity(0.06)], startPoint: .top, endPoint: .bottom)
                .allowsHitTesting(false)
        }
        .frame(height: frameHeight)
        .clipShape(RoundedRectangle(cornerRadius: BBCornerRadius.large, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: BBCornerRadius.large, style: .continuous)
                .strokeBorder(BBColor.separator, lineWidth: 1)
        )
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true)) {
                scanAtBottom = true
            }
        }
    }

    private var scanLineOffset: CGFloat {
        guard !reduceMotion else { return 0 }
        let travel = frameHeight / 2 - 6
        return scanAtBottom ? travel : -travel
    }
}

#Preview {
    BBScanningView(image: UIImage(systemName: "photo")!)
        .padding()
        .background(BBColor.background)
}
