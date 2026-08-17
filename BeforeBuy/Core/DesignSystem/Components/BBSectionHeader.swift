import SwiftUI

struct BBSectionHeader: View {
    let title: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        HStack {
            Text(title)
                .font(BBTypography.title2)
                .foregroundStyle(BBColor.textPrimary)
            Spacer()
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(BBColor.brand)
            }
        }
    }
}

#Preview {
    BBSectionHeader(title: "Considering", actionTitle: "See All") {}
        .padding()
        .background(BBColor.background)
}
