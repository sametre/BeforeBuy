import SwiftUI

/// - warning: generic notices (low confidence, shipping cost) — yellow.
/// - attention: renewals, trial expiration, return deadlines — coral.
/// - danger: critical/expired only — red.
enum BBSeverity {
    case warning, attention, danger
}

struct BBWarningCard: View {
    let title: String
    let message: String
    var severity: BBSeverity = .warning

    var body: some View {
        HStack(alignment: .top, spacing: BBSpacing.md) {
            Image(systemName: severity == .danger ? "exclamationmark.circle.fill" : "exclamationmark.triangle.fill")
                .foregroundStyle(color)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(BBColor.textPrimary)
                Text(message)
                    .font(.footnote)
                    .foregroundStyle(BBColor.textSecondary)
            }
            Spacer(minLength: 0)
        }
        .padding(BBSpacing.md)
        .background(color.opacity(0.12), in: RoundedRectangle(cornerRadius: BBCornerRadius.medium, style: .continuous))
    }

    private var color: Color {
        switch severity {
        case .warning: BBColor.warning
        case .attention: BBColor.attention
        case .danger: BBColor.danger
        }
    }
}

#Preview {
    VStack(spacing: BBSpacing.sm) {
        BBWarningCard(title: "Double-check the details", message: "We had trouble reading some details from this screenshot.")
        BBWarningCard(title: "Automatic renewal", message: "This subscription will continue until cancelled.", severity: .attention)
        BBWarningCard(title: "Subscription expired", message: "This plan is no longer active.", severity: .danger)
    }
    .padding()
    .background(BBColor.background)
}
