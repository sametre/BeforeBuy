import SwiftUI

/// Type scale built entirely on the system (San Francisco) font. Section,
/// body and supporting text use Dynamic-Type-scalable system text styles;
/// price numerals use explicit sizes per the BeforeBuy scale, scaled via
/// `@ScaledMetric` at the call site (see `BBPriceLabel`) so large numbers
/// still respect accessibility text sizes without ballooning layout.
enum BBTypography {
    static let largeTitle = Font.largeTitle.bold()
    static let title1 = Font.title.bold()
    static let title2 = Font.system(size: 22, weight: .bold)
    static let headline = Font.system(size: 17, weight: .semibold)
    static let cardHeadline = Font.system(size: 16, weight: .semibold)
    static let body = Font.system(size: 16, weight: .regular)
    static let callout = Font.callout
    static let subheadline = Font.subheadline
    static let footnote = Font.system(size: 14, weight: .regular)
    static let caption = Font.system(size: 13, weight: .regular)

    /// Base point sizes for price numerals — see `BBPriceLabel` for the
    /// Dynamic-Type-aware wrapper that should be used to render these.
    enum PriceSize {
        static let xl: CGFloat = 44
        static let hero: CGFloat = 38
        static let large: CGFloat = 30
        static let medium: CGFloat = 22
    }

    static func price(_ size: CGFloat, weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }
}
