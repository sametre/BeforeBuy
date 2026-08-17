import SwiftUI

struct BBErrorView: View {
    let title: String
    let message: String
    var primaryActionTitle: String = "Try Again"
    var primaryAction: (() -> Void)? = nil
    var secondaryActionTitle: String? = nil
    var secondaryAction: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: BBSpacing.md) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 36))
                .foregroundStyle(BBColor.danger)
            Text(title)
                .font(BBTypography.headline)
                .foregroundStyle(BBColor.textPrimary)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(BBColor.textSecondary)
                .multilineTextAlignment(.center)
            VStack(spacing: BBSpacing.sm) {
                if let primaryAction {
                    BBPrimaryButton(title: primaryActionTitle, action: primaryAction)
                }
                if let secondaryActionTitle, let secondaryAction {
                    Button(secondaryActionTitle, action: secondaryAction)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(BBColor.textSecondary)
                }
            }
            .padding(.top, BBSpacing.xs)
        }
        .padding(BBSpacing.xxl)
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    BBErrorView(
        title: "Could Not Read Screenshot",
        message: "We couldn't find any purchase information in this image.",
        primaryAction: {},
        secondaryActionTitle: "Edit Manually",
        secondaryAction: {}
    )
    .background(BBColor.background)
}
