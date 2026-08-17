import SwiftUI

struct BBLoadingView: View {
    var message: String = "Loading"

    var body: some View {
        VStack(spacing: BBSpacing.md) {
            ProgressView()
                .controlSize(.large)
                .tint(BBColor.brand)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(BBColor.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(BBSpacing.xxl)
    }
}

#Preview {
    BBLoadingView(message: "Loading purchases")
        .background(BBColor.background)
}
