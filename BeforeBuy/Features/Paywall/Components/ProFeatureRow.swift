import SwiftUI

struct ProFeatureRow: View {
    let icon: String
    let title: String

    var body: some View {
        HStack(spacing: BBSpacing.md) {
            Image(systemName: icon)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(BBColor.brand)
                .frame(width: 30, height: 30)
                .background(.white.opacity(0.09), in: RoundedRectangle(cornerRadius: 9))
            Text(title).font(.subheadline.weight(.medium))
            Spacer()
            Image(systemName: "checkmark").font(.caption.bold()).foregroundStyle(BBColor.success)
        }
        .foregroundStyle(.white)
    }
}
