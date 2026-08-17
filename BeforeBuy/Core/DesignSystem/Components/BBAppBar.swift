import SwiftUI

/// Custom compact top bar used in place of the system navigation bar on
/// screens that don't depend on native chrome (search fields, large-title
/// collapse). Centered title with circular icon buttons on either side.
struct BBAppBar: View {
    var title: String = ""
    var leadingIcon: String? = nil
    var leadingAction: (() -> Void)? = nil
    var trailingIcon: String? = nil
    var trailingAction: (() -> Void)? = nil

    var body: some View {
        HStack {
            button(icon: leadingIcon, action: leadingAction)
            Spacer()
            Text(title)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(BBColor.textPrimary)
                .lineLimit(1)
            Spacer()
            button(icon: trailingIcon, action: trailingAction)
        }
        .padding(.horizontal, BBSpacing.lg)
        .padding(.vertical, BBSpacing.sm)
    }

    @ViewBuilder
    private func button(icon: String?, action: (() -> Void)?) -> some View {
        if let icon, let action {
            Button(action: action) {
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(BBColor.textPrimary)
                    .frame(width: 32, height: 32)
                    .background(BBColor.surfaceSecondary, in: Circle())
            }
            .buttonStyle(.plain)
        } else {
            Color.clear.frame(width: 32, height: 32)
        }
    }
}

#Preview {
    VStack(spacing: BBSpacing.md) {
        BBAppBar(title: "Analyze Purchase", leadingIcon: nil, trailingIcon: "xmark", trailingAction: {})
        BBAppBar(title: "Adobe Creative Cloud", leadingIcon: "chevron.left", leadingAction: {})
    }
    .background(BBColor.background)
}
