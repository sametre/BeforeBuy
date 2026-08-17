import SwiftUI

struct ScreenshotPreviewView: View {
    let image: UIImage
    let onAnalyze: () -> Void
    let onChangeImage: () -> Void

    private let checks: [(icon: String, label: String, tone: BBCardTone)] = [
        ("tag", String(localized: "Price"), .brand),
        ("arrow.triangle.2.circlepath", String(localized: "Subscription"), .ai),
        ("hourglass", String(localized: "Trial"), .attention),
        ("calendar", String(localized: "Key dates"), .information)
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: BBSpacing.xl) {
                ZStack(alignment: .topTrailing) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 380)
                        .clipShape(RoundedRectangle(cornerRadius: BBCornerRadius.large, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: BBCornerRadius.large, style: .continuous)
                                .strokeBorder(BBColor.separator, lineWidth: 1)
                        )

                    Label("Ready to analyze", systemImage: "checkmark.circle.fill")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, BBSpacing.md)
                        .padding(.vertical, BBSpacing.sm)
                        .background(BBColor.success, in: Capsule())
                        .padding(BBSpacing.md)
                        .shadow(color: .black.opacity(0.12), radius: 8, y: 3)
                }
                .padding(.top, BBSpacing.lg)

                Text("BeforeBuy will check")
                    .font(BBTypography.headline)
                    .foregroundStyle(BBColor.textPrimary)

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: BBSpacing.sm) {
                    ForEach(checks, id: \.label) { check in
                        HStack(spacing: BBSpacing.sm) {
                            Image(systemName: check.icon)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(check.tone.accent)
                                .frame(width: 28, height: 28)
                                .background(check.tone.surface, in: Circle())
                            Text(check.label)
                                .font(.footnote.weight(.medium))
                                .foregroundStyle(BBColor.textPrimary)
                            Spacer(minLength: 0)
                        }
                        .padding(BBSpacing.sm)
                    }
                }
                .padding(.horizontal, BBSpacing.lg)

                VStack(spacing: BBSpacing.md) {
                    BBPrimaryButton(title: String(localized: "Analyze Purchase"), systemImage: "sparkles", action: onAnalyze)
                    Button("Change Image", action: onChangeImage)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(BBColor.textSecondary)
                }
                .padding(.horizontal, BBSpacing.lg)
                .padding(.top, BBSpacing.sm)
            }
            .padding(.bottom, BBSpacing.xxxl)
        }
        .background(BBColor.background)
    }
}

#Preview {
    ScreenshotPreviewView(
        image: UIImage(systemName: "photo")!,
        onAnalyze: {},
        onChangeImage: {}
    )
}
