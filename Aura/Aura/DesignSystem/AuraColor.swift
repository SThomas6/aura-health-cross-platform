import SwiftUI

extension Color {
    init(light: UInt32, dark: UInt32) {
        self = Color(UIColor { trait in
            trait.userInterfaceStyle == .dark ? UIColor(hex: dark) : UIColor(hex: light)
        })
    }

    init(hex: UInt32) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b)
    }
}

private extension UIColor {
    convenience init(hex: UInt32) {
        let r = CGFloat((hex >> 16) & 0xFF) / 255.0
        let g = CGFloat((hex >> 8) & 0xFF) / 255.0
        let b = CGFloat(hex & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b, alpha: 1.0)
    }
}

/// Aura brand palette — preserves the Android Material 3 Expressive scheme
/// while mapping to iOS-native semantic slots so dark mode works correctly.
enum AuraPalette {
    // Primary (mint/teal — the brand color)
    static let primary             = Color(light: 0x0E7C66, dark: 0x6ED5BF)
    static let onPrimary           = Color(light: 0xFFFFFF, dark: 0x003A2C)
    static let primaryContainer    = Color(light: 0xB8ECDC, dark: 0x004C3C)
    static let onPrimaryContainer  = Color(light: 0x002018, dark: 0xB8ECDC)

    // Secondary (muted sage)
    static let secondary           = Color(light: 0x4B635B, dark: 0xB3CDBF)
    static let onSecondary         = Color(light: 0xFFFFFF, dark: 0x1A332A)
    static let secondaryContainer  = Color(light: 0xCEE9DE, dark: 0x335149)
    static let onSecondaryContainer = Color(light: 0x08201A, dark: 0xCEE9DE)

    // Tertiary (cool blue accent)
    static let tertiary            = Color(light: 0x3E6374, dark: 0xA6CDDF)
    static let onTertiary          = Color(light: 0xFFFFFF, dark: 0x0B2A36)
    static let tertiaryContainer   = Color(light: 0xC2E8FC, dark: 0x214B5B)
    static let onTertiaryContainer = Color(light: 0x001F2A, dark: 0xC2E8FC)

    // Error
    static let error               = Color(light: 0xB3261E, dark: 0xF2B8B5)
    static let onError             = Color(light: 0xFFFFFF, dark: 0x601410)
    static let errorContainer      = Color(light: 0xFFDAD6, dark: 0x8C1D18)
    static let onErrorContainer    = Color(light: 0x410002, dark: 0xF9DEDC)

    // Surfaces
    static let background          = Color(light: 0xF3FAF7, dark: 0x0B1613)
    static let onBackground        = Color(light: 0x0A2F28, dark: 0xE6F4EE)
    static let surface             = Color(light: 0xFFFFFF, dark: 0x121E1A)
    static let onSurface           = Color(light: 0x0A2F28, dark: 0xE6F4EE)
    static let surfaceVariant      = Color(light: 0xC4D7CE, dark: 0x2E463F)
    static let onSurfaceVariant    = Color(light: 0x3F5A52, dark: 0xA7C1B8)
    static let outline             = Color(light: 0x6F8A81, dark: 0x6F8A81)
    static let outlineVariant      = Color(light: 0xC4D7CE, dark: 0x2E463F)

    // Surface elevation tiers
    static let surfaceLowest       = Color(light: 0xFFFFFF, dark: 0x0B1613)
    static let surfaceLow          = Color(light: 0xF4F9F6, dark: 0x182621)
    static let surfaceMedium       = Color(light: 0xEDF4F0, dark: 0x1D2C27)
    static let surfaceHigh         = Color(light: 0xE5EFEA, dark: 0x233530)
    static let surfaceHighest      = Color(light: 0xDCE9E3, dark: 0x2B403A)

    // iOS-native grouped list backgrounds use these
    /// Use this for screen backgrounds on screens that feel like grouped lists (settings, profile).
    static let groupedBackground   = Color(.systemGroupedBackground)
    /// Use this for cells/cards on grouped backgrounds.
    static let groupedSurface      = Color(.secondarySystemGroupedBackground)
}

/// Severity 1–10 gradient. Index = severity - 1.
enum AuraSeverity {
    private static let scale: [UInt32] = [
        0x7FD3BF, 0x8FD4AE, 0xB5D79C, 0xD7D38A, 0xF0C37C,
        0xF5A36E, 0xF08864, 0xE56F5C, 0xD45854, 0xB3434B
    ]

    static func color(for severity: Int) -> Color {
        let clamped = max(1, min(10, severity))
        return Color(hex: scale[clamped - 1])
    }

    /// Slightly desaturated version for backgrounds/pills.
    static func tint(for severity: Int) -> Color {
        color(for: severity).opacity(0.18)
    }

    static func label(for severity: Int) -> String {
        switch severity {
        case 1...3: return "Mild"
        case 4...6: return "Moderate"
        case 7...8: return "Severe"
        default:    return "Critical"
        }
    }
}
