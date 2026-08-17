import SwiftUI

struct AnalyzeLandingView: View {
    let onPickScreenshot: () -> Void
    let onPasteLink: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: BBSpacing.xl)

            illustration
                .padding(.bottom, BBSpacing.xl)

            VStack(spacing: BBSpacing.sm) {
                Text("Know before\nyou buy.")
                    .font(BBTypography.title1)
                    .foregroundStyle(BBColor.textPrimary)
                    .multilineTextAlignment(.center)

                Text("Understand the real cost in seconds.")
                    .font(.body)
                    .foregroundStyle(BBColor.textSecondary)
                    .multilineTextAlignment(.center)
            }

            Spacer(minLength: BBSpacing.xl)

            VStack(spacing: BBSpacing.md) {
                BBPrimaryButton(title: String(localized: "Analyze Screenshot"), systemImage: "viewfinder", action: onPickScreenshot)

                Button(action: onPasteLink) {
                    Text("Paste a link")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(BBColor.ai)
                }

                Text("Share directly from Safari, Instagram, TikTok and more.")
                    .font(.caption)
                    .foregroundStyle(BBColor.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.top, BBSpacing.xs)
            }
            .padding(.horizontal, BBSpacing.lg)
            .padding(.bottom, BBSpacing.xl)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background { BBAdaptiveBackground(style: .analyze) }
    }

    // MARK: Illustration

    private var illustration: some View {
        ZStack {
            mockScreenshotCard

            chip(String(localized: "₺499 / mo"), tone: .brand)
                .offset(x: -92, y: -108)

            chip(String(localized: "7-day trial"), tone: .information)
                .offset(x: 88, y: -58)

            chip(String(localized: "Renews automatically"), tone: .attention)
                .offset(x: -60, y: 118)

            magnifierBadge
                .offset(x: 88, y: 78)
        }
        .frame(height: 280)
        .accessibilityHidden(true)
    }

    private var mockScreenshotCard: some View {
        RoundedRectangle(cornerRadius: BBCornerRadius.large, style: .continuous)
            .fill(BBColor.surface)
            .frame(width: 184, height: 224)
            .overlay(alignment: .topLeading) {
                VStack(alignment: .leading, spacing: 10) {
                    RoundedRectangle(cornerRadius: 4).fill(BBColor.surfaceSecondary).frame(width: 84, height: 9)
                    RoundedRectangle(cornerRadius: 4).fill(BBColor.surfaceSecondary).frame(width: 120, height: 9)
                    RoundedRectangle(cornerRadius: 10).fill(BBColor.surfaceSecondary).frame(height: 58)
                        .padding(.top, 6)
                    RoundedRectangle(cornerRadius: 4).fill(BBColor.surfaceSecondary).frame(width: 60, height: 9)
                        .padding(.top, 6)
                }
                .padding(18)
            }
            .overlay(
                RoundedRectangle(cornerRadius: BBCornerRadius.large, style: .continuous)
                    .strokeBorder(BBColor.separator, lineWidth: 1)
            )
            .overlay(alignment: .topTrailing) {
                ZStack {
                    Circle().fill(BBColor.success).frame(width: 26, height: 26)
                    Image(systemName: "checkmark")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(.white)
                }
                .offset(x: 8, y: -8)
            }
            .rotationEffect(.degrees(-4))
            .shadow(color: .black.opacity(0.07), radius: 18, y: 10)
    }

    private var magnifierBadge: some View {
        ZStack {
            Circle().fill(BBColor.ai).frame(width: 54, height: 54)
            Image(systemName: "magnifyingglass")
                .font(.system(size: 21, weight: .semibold))
                .foregroundStyle(.white)
        }
        .shadow(color: BBColor.ai.opacity(0.35), radius: 12, y: 5)
    }

    private func chip(_ text: String, tone: BBCardTone) -> some View {
        Text(text)
            .font(.caption.weight(.semibold))
            .foregroundStyle(tone.accent)
            .padding(.horizontal, BBSpacing.md)
            .padding(.vertical, BBSpacing.sm)
            .background(tone.surface, in: Capsule())
            .overlay(Capsule().strokeBorder(BBColor.separator, lineWidth: 1))
            .shadow(color: .black.opacity(0.05), radius: 6, y: 3)
    }
}

#Preview {
    AnalyzeLandingView(onPickScreenshot: {}, onPasteLink: {})
}

#Preview("Dark") {
    AnalyzeLandingView(onPickScreenshot: {}, onPasteLink: {})
        .preferredColorScheme(.dark)
}
