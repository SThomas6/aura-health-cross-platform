import SwiftUI

/// Card linking from Home to the Trends tab. Shows an inline mini line chart
/// of severity over the last 7 days plus a chevron to push.
struct TrendPreviewCard: View {
    let series: ChartSeries
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(alignment: .center, spacing: AuraSpacing.sm) {
                ZStack {
                    RoundedRectangle(cornerRadius: AuraRadius.sm, style: .continuous)
                        .fill(AuraPalette.primary.opacity(0.18))
                    Image(systemName: "chart.xyaxis.line")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(AuraPalette.primary)
                }
                .frame(width: 44, height: 44)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Trends")
                        .font(AuraType.headline)
                        .foregroundStyle(AuraPalette.onSurface)
                    Text("\(series.name) · last 7 days")
                        .font(AuraType.footnote)
                        .foregroundStyle(AuraPalette.onSurfaceVariant)
                }

                Spacer()

                MetricSparkline(points: Array(series.points.suffix(7)),
                                color: series.color,
                                height: 36,
                                showsArea: false)
                    .frame(width: 80)
                    .padding(.trailing, 4)

                Image(systemName: "chevron.right")
                    .font(.footnote.bold())
                    .foregroundStyle(AuraPalette.onSurfaceVariant)
            }
            .padding(AuraSpacing.md)
            .background(
                RoundedRectangle(cornerRadius: AuraRadius.lg, style: .continuous)
                    .fill(AuraPalette.surface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: AuraRadius.lg, style: .continuous)
                    .strokeBorder(AuraPalette.outlineVariant.opacity(0.5), lineWidth: 0.5)
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    TrendPreviewCard(series: MockData.severityTrendSeries, action: {})
        .padding()
        .background(AuraPalette.background)
}
