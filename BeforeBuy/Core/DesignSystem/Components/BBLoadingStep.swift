import SwiftUI

struct BBLoadingStep: View {
    enum State { case pending, active, done }

    let title: String
    let state: State

    var body: some View {
        HStack(spacing: BBSpacing.md) {
            icon.frame(width: 22, height: 22)

            Text(title + (state == .active ? "…" : ""))
                .font(.body.weight(state == .active ? .semibold : .regular))
                .foregroundStyle(state == .pending ? BBColor.textSecondary : BBColor.textPrimary)

            Spacer()
        }
        .opacity(state == .pending ? 0.55 : 1)
        .animation(BBMotion.gentle, value: state)
    }

    @ViewBuilder
    private var icon: some View {
        switch state {
        case .done:
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(BBColor.success)
        case .active:
            ProgressView()
                .tint(BBColor.ai)
        case .pending:
            Circle()
                .strokeBorder(BBColor.separator, lineWidth: 1.5)
        }
    }
}

#Preview {
    VStack(alignment: .leading, spacing: BBSpacing.lg) {
        BBLoadingStep(title: "Screenshot imported", state: .done)
        BBLoadingStep(title: "Reading the purchase", state: .active)
        BBLoadingStep(title: "Finding prices", state: .pending)
    }
    .padding()
    .background(BBColor.background)
}
