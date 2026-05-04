import Foundation
import CoreGraphics

/// Spacing scale tuned for iOS density (slightly tighter than the Android M3 defaults).
enum AuraSpacing {
    static let xxs: CGFloat = 4
    static let xs: CGFloat  = 8
    static let sm: CGFloat  = 12
    static let md: CGFloat  = 16
    static let lg: CGFloat  = 20
    static let xl: CGFloat  = 24
    static let xxl: CGFloat = 32
    static let xxxl: CGFloat = 48

    /// Standard horizontal screen edge inset on iOS.
    static let screenHorizontal: CGFloat = 16

    /// Section-to-section vertical breathing room.
    static let section: CGFloat = 24
}

/// Corner radii — softer than M3 to match iOS visual language.
enum AuraRadius {
    static let xs: CGFloat = 6
    static let sm: CGFloat = 10
    static let md: CGFloat = 14
    static let lg: CGFloat = 18
    static let xl: CGFloat = 24
    static let pill: CGFloat = 999
}
