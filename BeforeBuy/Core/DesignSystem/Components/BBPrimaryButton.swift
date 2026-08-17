import SwiftUI

struct BBPrimaryButton: View {
    let title: String
    var systemImage: String? = nil
    var isLoading: Bool = false
    var isDisabled: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: BBSpacing.sm) {
                if isLoading {
                    ProgressView()
                        .tint(BBColor.onAccent)
                } else {
                    if let systemImage {
                        Image(systemName: systemImage)
                    }
                    Text(title)
                        .font(BBTypography.headline)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, BBSpacing.md)
        }
        .buttonStyle(BBPrimaryButtonStyle())
        .disabled(isDisabled || isLoading)
        .opacity(isDisabled ? 0.5 : 1)
    }
}

private struct BBPrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(BBColor.onAccent)
            .background(BBColor.brand, in: RoundedRectangle(cornerRadius: BBCornerRadius.button, style: .continuous))
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(BBMotion.quick, value: configuration.isPressed)
    }
}

#Preview {
    VStack(spacing: BBSpacing.lg) {
        BBPrimaryButton(title: "Analyze Screenshot", systemImage: "viewfinder") {}
        BBPrimaryButton(title: "Saving", isLoading: true) {}
        BBPrimaryButton(title: "Disabled", isDisabled: true) {}
    }
    .padding()
    .background(BBColor.background)
}
