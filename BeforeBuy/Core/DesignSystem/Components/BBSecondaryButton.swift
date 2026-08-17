import SwiftUI

struct BBSecondaryButton: View {
    let title: String
    var systemImage: String? = nil
    var isDisabled: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: BBSpacing.sm) {
                if let systemImage {
                    Image(systemName: systemImage)
                }
                Text(title)
                    .font(BBTypography.headline)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, BBSpacing.md)
        }
        .buttonStyle(BBSecondaryButtonStyle())
        .disabled(isDisabled)
        .opacity(isDisabled ? 0.5 : 1)
    }
}

private struct BBSecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(BBColor.textPrimary)
            .background(BBColor.surfaceSecondary, in: RoundedRectangle(cornerRadius: BBCornerRadius.button, style: .continuous))
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(BBMotion.quick, value: configuration.isPressed)
    }
}

#Preview {
    BBSecondaryButton(title: "Paste Link", systemImage: "link") {}
        .padding()
        .background(BBColor.background)
}
