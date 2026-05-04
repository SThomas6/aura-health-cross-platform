import SwiftUI

/// Small uppercase tracked monospaced label used at the top of hero cards,
/// section headers, and stat blocks.
///
/// Examples used in the app:
/// - `EyebrowLabel("THIS WEEK")` on Home hero
/// - `EyebrowLabel("GEMINI · PRIVATE")` on Analysis IntroCard
/// - `EyebrowLabel("OFFLINE · PDF")` on HealthReport hero
/// - `EyebrowLabel("7 DAYS")` on Insights dashboard
/// - `EyebrowLabel("SYMPTOM")` on LogDetail SeverityHero
struct EyebrowLabel: View {
    let text: String
    var color: Color = AuraPalette.onSurfaceVariant

    init(_ text: String, color: Color = AuraPalette.onSurfaceVariant) {
        self.text = text
        self.color = color
    }

    var body: some View {
        Text(text)
            .eyebrowStyle()
            .foregroundStyle(color)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Monospaced numeric/timestamp text. Use for everything quantitative —
/// severity numerals, dose timestamps, "Lasted Xd Yh" pills, stat readouts.
struct MonoText: View {
    let text: String
    var font: Font = AuraType.monoBody
    var color: Color = AuraPalette.onSurface

    init(_ text: String, font: Font = AuraType.monoBody, color: Color = AuraPalette.onSurface) {
        self.text = text
        self.font = font
        self.color = color
    }

    var body: some View {
        Text(text)
            .font(font)
            .monospacedDigit()
            .foregroundStyle(color)
    }
}

#Preview("Eyebrow + Mono") {
    VStack(alignment: .leading, spacing: 16) {
        EyebrowLabel("THIS WEEK")
        EyebrowLabel("GEMINI · PRIVATE", color: AuraPalette.primary)
        EyebrowLabel("ON DEVICE ONLY", color: AuraPalette.onPrimaryContainer)
        Divider()
        MonoText("7,842", font: AuraType.monoStatLarge)
        MonoText("9:42 AM · 2h 14m", font: AuraType.monoFootnote, color: AuraPalette.onSurfaceVariant)
        MonoText("8", font: AuraType.monoSeverityHero, color: AuraSeverity.color(for: 8))
    }
    .padding()
    .background(AuraPalette.background)
}
