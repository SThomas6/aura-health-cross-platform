import SwiftUI

/// Empty-state placeholder shown inside chart cards when there's no data
/// to render — e.g. before any symptom is logged. Custom illustration
/// (gradient circle + SF Symbol) instead of `ContentUnavailableView` so it
/// matches the Android pattern.
struct EmptyChartState: View {
    let title: String
    let message: String
    var symbol: String = "sparkles"
    var ctaTitle: String? = nil
    var ctaAction: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: AuraSpacing.md) {
            ZStack {
                HeroGradientBackground(variant: .brand)
                    .frame(width: 88, height: 88)
                    .clipShape(Circle())
                Image(systemName: symbol)
                    .font(.system(size: 36, weight: .semibold))
                    .foregroundStyle(.white)
            }
            Text(title)
                .font(AuraType.title3)
                .foregroundStyle(AuraPalette.onSurface)
                .multilineTextAlignment(.center)
            Text(message)
                .font(AuraType.subheadline)
                .foregroundStyle(AuraPalette.onSurfaceVariant)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 280)
            if let ctaTitle, let ctaAction {
                PillButton(symbol: "plus", title: ctaTitle, style: .filled, action: ctaAction)
                    .padding(.top, AuraSpacing.xs)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AuraSpacing.xl)
    }
}

#Preview {
    VStack(spacing: 24) {
        EmptyChartState(
            title: "No analyses yet",
            message: "Run your first AI analysis to spot patterns in your recent symptoms and health data.",
            symbol: "sparkles",
            ctaTitle: "Run analysis",
            ctaAction: {}
        )
        Divider()
        EmptyChartState(
            title: "Log your first symptom from Home to unlock the chart.",
            message: "Trends light up once you have a few days of data.",
            symbol: "chart.xyaxis.line"
        )
    }
    .padding()
    .background(AuraPalette.background)
}
