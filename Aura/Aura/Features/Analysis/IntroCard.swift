import SwiftUI

/// Hero card at the top of AnalysisRunner. Brand gradient + sparkle SF Symbol
/// + "GEMINI · PRIVATE" mono eyebrow + headline + privacy explainer.
struct IntroCard: View {
    var body: some View {
        ZStack(alignment: .leading) {
            HeroGradientBackground(variant: .brand)
            VStack(alignment: .leading, spacing: AuraSpacing.sm) {
                HStack(spacing: 6) {
                    Image(systemName: "sparkles")
                        .foregroundStyle(.white)
                    EyebrowLabel("GEMINI · PRIVATE", color: .white.opacity(0.85))
                }
                Text("AI correlation check")
                    .font(AuraType.title2)
                    .foregroundStyle(.white)
                Text("Aura strips your name, exact date of birth, and any doctor names before any data leaves your phone.")
                    .font(AuraType.subheadline)
                    .foregroundStyle(.white.opacity(0.9))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(AuraSpacing.lg)
        }
        .clipShape(RoundedRectangle(cornerRadius: AuraRadius.xl, style: .continuous))
    }
}
