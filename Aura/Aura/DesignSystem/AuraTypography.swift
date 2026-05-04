import SwiftUI

/// iOS-native type ramp using SF Pro (system font) for body/headlines, with a
/// monospaced ramp restored for quantitative/clinical readouts (timestamps,
/// severity numerals, eyebrow tags like "GEMINI · PRIVATE").
///
/// The Android app uses Plus Jakarta Sans + JetBrains Mono. On iOS we keep
/// system fonts (no remote download dependency) but preserve the load-bearing
/// monospaced family because it's a brand-identity surface — every "ON DEVICE
/// ONLY", "OFFLINE · PDF", "THIS WEEK", and severity hero number on Android
/// uses mono and we'd lose the clinical feel without it.
enum AuraType {
    // MARK: Display & headlines

    static let largeTitle = Font.system(.largeTitle, design: .default, weight: .bold)        // 34pt
    static let title1     = Font.system(.title, design: .default, weight: .bold)             // 28pt
    static let title2     = Font.system(.title2, design: .default, weight: .semibold)        // 22pt
    static let title3     = Font.system(.title3, design: .default, weight: .semibold)        // 20pt

    // MARK: Body & navigation

    static let headline   = Font.system(.headline, design: .default)                         // 17pt semibold
    static let body       = Font.system(.body, design: .default)                             // 17pt regular
    static let callout    = Font.system(.callout, design: .default)                          // 16pt regular
    static let subheadline = Font.system(.subheadline, design: .default)                     // 15pt regular
    static let footnote   = Font.system(.footnote, design: .default)                         // 13pt regular
    static let caption    = Font.system(.caption, design: .default)                          // 12pt regular
    static let caption2   = Font.system(.caption2, design: .default)                         // 11pt regular

    // MARK: Rounded numeric (for hero/metric numbers — feels modern, not clinical)

    static let metricLarge   = Font.system(.title, design: .rounded, weight: .bold)
    static let metricMedium  = Font.system(.title3, design: .rounded, weight: .semibold)

    // MARK: Monospaced ramp — load-bearing brand surface
    //
    // Use these whenever the value is a number, a timestamp, or a tracked
    // uppercase eyebrow tag. Apply via `.font(AuraType.monoX)` and pair with
    // `.monospacedDigit()` on numeric content for stable column widths.

    /// 72pt mono — the LogSymptom severity hero number ("/10").
    static let monoSeverityHero = Font.system(size: 72, weight: .bold, design: .monospaced)

    /// 56pt mono — alternate hero numerals (LogDetail SeverityHero "8 / 10").
    static let monoHeroLarge = Font.system(size: 56, weight: .bold, design: .monospaced)

    /// 28pt mono — Stat block large numerals on Insights dashboard.
    static let monoStatLarge = Font.system(size: 28, weight: .bold, design: .monospaced)

    /// 20pt mono — Metric mini-card big number on Home.
    static let monoMetric = Font.system(size: 20, weight: .semibold, design: .monospaced)

    /// 17pt mono body (timestamps in row subtitles, "Lasted Xd Yh" pill).
    static let monoBody = Font.system(.body, design: .monospaced, weight: .medium)

    /// 13pt mono footnote — recent-row timestamps, dose-event "Snoozed until ..." line.
    static let monoFootnote = Font.system(.footnote, design: .monospaced, weight: .medium)

    /// 11pt mono caption — eyebrows like "GEMINI · PRIVATE", "ON DEVICE ONLY",
    /// "OFFLINE · PDF", "THIS WEEK", "SYMPTOM", "7 DAYS". Always uppercase,
    /// always tracked (~0.8). Apply with `.tracking(0.8)`.
    static let monoEyebrow = Font.system(.caption2, design: .monospaced, weight: .semibold)

    /// 10pt mono — ultra-small eyebrows on dense rows, status pill text.
    static let monoMicro = Font.system(size: 10, weight: .medium, design: .monospaced)
}

extension View {
    /// Shorthand for the eyebrow-label visual treatment: uppercased mono +
    /// 0.8pt tracking. Pair with `.foregroundStyle(.onSurfaceVariant)` for
    /// the typical low-contrast eyebrow look.
    func eyebrowStyle() -> some View {
        self
            .font(AuraType.monoEyebrow)
            .tracking(0.8)
            .textCase(.uppercase)
    }
}
