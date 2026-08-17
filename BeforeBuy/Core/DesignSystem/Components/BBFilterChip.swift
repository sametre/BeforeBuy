import SwiftUI

struct BBFilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.medium))
                .padding(.horizontal, BBSpacing.md)
                .padding(.vertical, BBSpacing.sm)
                .background(isSelected ? BBColor.brand : BBColor.surfaceSecondary, in: Capsule())
                .foregroundStyle(isSelected ? BBColor.onAccent : BBColor.textPrimary)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    HStack {
        BBFilterChip(title: "All", isSelected: true) {}
        BBFilterChip(title: "Considering", isSelected: false) {}
    }
    .padding()
    .background(BBColor.background)
}
