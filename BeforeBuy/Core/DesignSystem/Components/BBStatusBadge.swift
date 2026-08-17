import SwiftUI

struct BBStatusBadge: View {
    let status: PurchaseStatus

    var body: some View {
        Text(status.displayName)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, BBSpacing.sm)
            .padding(.vertical, 4)
            .background(color.opacity(0.15), in: Capsule())
            .foregroundStyle(color)
    }

    private var color: Color {
        switch status {
        case .considering: BBColor.brand
        case .purchased: BBColor.success
        case .returned, .cancelled, .ignored: BBColor.textSecondary
        case .expired: BBColor.danger
        }
    }
}

#Preview {
    HStack(spacing: BBSpacing.sm) {
        ForEach(PurchaseStatus.allCases, id: \.self) { status in
            BBStatusBadge(status: status)
        }
    }
    .padding()
    .background(BBColor.background)
}
