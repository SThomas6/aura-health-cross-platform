import SwiftUI

/// Reusable gradient background for hero cards — matches the Android
/// `auraHeroGradient` (and its severity- and guidance-tinted variants).
///
/// Variants:
/// - `.brand` — default 2-stop primary→secondary; used on Home hero, Onboarding cards
/// - `.severity(severity:)` — 3-stop ink → primary → severity color; used on LogDetail SeverityHero
/// - `.guidance(_:)` — 3-stop tinted by AnalysisGuidance / SeverityTier; used on AnalysisDetail GuidanceHero
/// - `.attention` — amber-tinted variant for "Watch" tier
/// - `.urgent` — red-tinted variant for "Urgent" tier
///
/// Usage:
/// ```swift
/// VStack { ... }
///     .background(HeroGradientBackground(variant: .brand))
/// ```
struct HeroGradientBackground: View {
    enum Variant: Equatable {
        case brand
        case severity(Int)               // 1...10
        case guidance(AnalysisGuidance)
        case attention                   // amber/watch
        case urgent                      // red/seek-advice
    }

    let variant: Variant

    var body: some View {
        LinearGradient(
            colors: stops,
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private var stops: [Color] {
        switch variant {
        case .brand:
            return [
                AuraPalette.primaryContainer,
                AuraPalette.secondaryContainer
            ]
        case .severity(let s):
            // Ink → primary → severity color (ink darkest)
            return [
                Color(light: 0x0A2F28, dark: 0x182621),    // AuraInk
                AuraPalette.primary.opacity(0.85),
                AuraSeverity.color(for: s).opacity(0.95)
            ]
        case .guidance(let g):
            switch g {
            case .allClear: return Self.allClearStops
            case .attention: return Self.attentionStops
            }
        case .attention:
            return Self.attentionStops
        case .urgent:
            return Self.urgentStops
        }
    }

    private static let allClearStops: [Color] = [
        Color(hex: 0x0E7C66),
        Color(hex: 0x4FB59C),
        Color(hex: 0xB8ECDC)
    ]
    private static let attentionStops: [Color] = [
        Color(hex: 0x8C5A1F),
        Color(hex: 0xCB8A3D),
        Color(hex: 0xF5C57A)
    ]
    private static let urgentStops: [Color] = [
        Color(hex: 0x6B1717),
        Color(hex: 0xB00020),
        Color(hex: 0xE5806A)
    ]
}

#Preview("Hero gradient variants") {
    ScrollView {
        VStack(spacing: 12) {
            ForEach([
                ("Brand", HeroGradientBackground.Variant.brand),
                ("Severity 3", .severity(3)),
                ("Severity 7", .severity(7)),
                ("Severity 10", .severity(10)),
                ("All clear", .guidance(.allClear)),
                ("Attention", .guidance(.attention)),
                ("Urgent", .urgent)
            ], id: \.0) { name, v in
                ZStack(alignment: .leading) {
                    HeroGradientBackground(variant: v)
                    VStack(alignment: .leading) {
                        EyebrowLabel("VARIANT", color: .white.opacity(0.85))
                        Text(name)
                            .font(AuraType.title2)
                            .foregroundStyle(.white)
                    }
                    .padding(20)
                }
                .frame(height: 110)
                .clipShape(RoundedRectangle(cornerRadius: 24))
            }
        }
        .padding()
    }
    .background(AuraPalette.background)
}
