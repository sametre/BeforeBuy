import SwiftUI

struct BBIconButton: View {
    let systemImage: String
    var tone: BBCardTone = .neutral
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(tone == .neutral ? BBColor.textPrimary : tone.accent)
                .frame(width: 40, height: 40)
                .background(tone == .neutral ? BBColor.surfaceSecondary : tone.surface, in: Circle())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    HStack(spacing: BBSpacing.md) {
        BBIconButton(systemImage: "gearshape", action: {})
        BBIconButton(systemImage: "bell", tone: .attention, action: {})
    }
    .padding()
    .background(BBColor.background)
}
