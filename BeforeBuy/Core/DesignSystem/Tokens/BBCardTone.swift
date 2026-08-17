import SwiftUI

/// Semantic card variants. Views pick a tone by meaning, not by color, so
/// the palette stays coherent instead of becoming decorative rainbow noise.
enum BBCardTone {
    case neutral
    case brand
    case ai
    case information
    case success
    case attention
    case warning

    var surface: Color {
        switch self {
        case .neutral: BBColor.surface
        case .brand: BBColor.surfaceCream
        case .ai: BBColor.surfaceAI
        case .information: BBColor.surfaceInformation
        case .success: BBColor.success.opacity(0.12)
        case .attention: BBColor.surfaceAttention
        case .warning: BBColor.warning.opacity(0.14)
        }
    }

    var accent: Color {
        switch self {
        case .neutral: BBColor.textSecondary
        case .brand: BBColor.brand
        case .ai: BBColor.ai
        case .information: BBColor.information
        case .success: BBColor.success
        case .attention: BBColor.attention
        case .warning: BBColor.warning
        }
    }
}
