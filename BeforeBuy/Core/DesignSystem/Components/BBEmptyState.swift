import SwiftUI

struct BBEmptyState: View {
    let systemImage: String
    let title: String
    let message: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: BBSpacing.md) {
            Image(systemName: systemImage)
                .font(.system(size: 40))
                .foregroundStyle(BBColor.textSecondary)
            Text(title)
                .font(BBTypography.headline)
                .foregroundStyle(BBColor.textPrimary)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(BBColor.textSecondary)
                .multilineTextAlignment(.center)
            if let actionTitle, let action {
                BBPrimaryButton(title: actionTitle, action: action)
                    .padding(.top, BBSpacing.sm)
            }
        }
        .padding(BBSpacing.xxl)
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    BBEmptyState(
        systemImage: "tray",
        title: "No Purchases Yet",
        message: "Analyze a screenshot to start building your purchase history.",
        actionTitle: "Analyze Purchase",
        action: {}
    )
    .background(BBColor.background)
}
