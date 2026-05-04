import SwiftUI

/// Hero block at the top of AnalysisDetail. Tier-coloured gradient (brand,
/// amber-watch, or red-urgent) with mono eyebrow + headline + completed
/// timestamp + GuidancePill.
struct GuidanceHero: View {
    let run: AnalysisRun

    private var variant: HeroGradientBackground.Variant {
        switch run.guidance {
        case .allClear:  return .guidance(.allClear)
        case .attention: return .urgent
        }
    }

    var body: some View {
        ZStack(alignment: .leading) {
            HeroGradientBackground(variant: variant)
            VStack(alignment: .leading, spacing: AuraSpacing.sm) {
                HStack(spacing: 6) {
                    Image(systemName: "sparkles")
                        .foregroundStyle(.white)
                    EyebrowLabel("GEMINI · PRIVATE", color: .white.opacity(0.85))
                    Spacer()
                    GuidancePill(guidance: run.guidance)
                }
                Text(run.headline)
                    .font(AuraType.title2)
                    .foregroundStyle(.white)
                MonoText(timestamp,
                         font: AuraType.monoFootnote,
                         color: .white.opacity(0.85))
            }
            .padding(AuraSpacing.lg)
        }
        .clipShape(RoundedRectangle(cornerRadius: AuraRadius.xl, style: .continuous))
    }

    private var timestamp: String {
        let f = DateFormatter()
        f.dateFormat = "d MMM yyyy · HH:mm"
        return f.string(from: run.completedAt)
    }
}
