import SwiftUI

/// Semantic color tokens. Views should never reference raw hex values or
/// system colors directly — always go through `BBColor` so the palette can
/// be tuned from one place.
///
/// Color is used intentionally, not decoratively: brand (CTAs), ai (AI-powered
/// insights only), information (neutral detected data), success, attention
/// (renewals/deadlines/trials), warning, and danger (destructive/critical only).
enum BBColor {
    static let background = Color("BBBackground")
    static let surface = Color("BBSurface")
    static let surfaceSecondary = Color("BBSurfaceSecondary")

    /// Brand orange. Main CTA, BeforeBuy identity, the Analyze action.
    static let brand = Color("BBBrand")
    /// AI-powered analysis, intelligent insights, Pro analysis. Use sparingly.
    static let ai = Color("BBAI")
    /// Neutral informational insights: detected prices, purchase facts.
    static let information = Color("BBInformation")
    static let success = Color("BBSuccess")
    /// Renewals, return deadlines, trial expiration — urgency without alarm.
    static let attention = Color("BBAttention")
    static let warning = Color("BBWarningColor")
    /// Reserved for critical errors and destructive actions only.
    static let danger = Color("BBDanger")

    /// Fixed dark foreground for text/icons placed on a bright accent fill
    /// (brand, attention, warning, information, success). Non-adaptive by
    /// design: it must stay legible against the same fill in both appearances.
    static let onAccent = Color(red: 0.11, green: 0.07, blue: 0.02)
    /// Foreground for content on the `ai` fill, which is dark/saturated
    /// enough to carry white text and icons.
    static let onAI = Color.white

    /// Soft tinted surfaces for layered, contextual card backgrounds.
    static let surfaceCream = Color("BBSurfaceCream")
    static let surfaceAI = Color("BBSurfaceAI")
    static let surfaceInformation = Color("BBSurfaceInformation")
    static let surfaceAttention = Color("BBSurfaceAttention")

    static let textPrimary = Color("BBTextPrimary")
    static let textSecondary = Color("BBTextSecondary")
    static let textTertiary = Color("BBTextSecondary").opacity(0.7)

    static let separator = Color("BBTextPrimary").opacity(0.08)
}
