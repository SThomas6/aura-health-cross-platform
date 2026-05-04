import SwiftUI

/// Mini Health Connect / HealthKit metric card with sparkline.
/// Used inside the horizontally-scrolling Health Dashboard section on Home.
struct MetricMiniCard: View {
    let snapshot: HealthMetricSnapshot
    let sparkline: [ChartPoint]
    var width: CGFloat = 168

    var body: some View {
        VStack(alignment: .leading, spacing: AuraSpacing.xs) {
            HStack {
                ZStack {
                    Circle()
                        .fill(tint.opacity(0.18))
                    Image(systemName: snapshot.metric.symbolName)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(tint)
                }
                .frame(width: 28, height: 28)
                Spacer()
                trendIcon
            }
            Text(snapshot.metric.displayName)
                .font(AuraType.footnote)
                .foregroundStyle(AuraPalette.onSurfaceVariant)
                .lineLimit(1)
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(snapshot.latestValue)
                    .font(AuraType.monoMetric)
                    .monospacedDigit()
                    .foregroundStyle(AuraPalette.onSurface)
                Text(snapshot.metric.unit)
                    .font(AuraType.caption)
                    .foregroundStyle(AuraPalette.onSurfaceVariant)
            }
            MetricSparkline(points: sparkline, color: tint, height: 36)
        }
        .frame(width: width, alignment: .leading)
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

    private var tint: Color {
        switch snapshot.metric {
        case .steps:           return AuraPalette.primary
        case .heartRate:       return AuraSeverity.color(for: 8)
        case .sleep:           return AuraPalette.tertiary
        case .weight:          return AuraPalette.secondary
        case .bodyFat:         return AuraPalette.secondary
        case .respiratoryRate: return AuraPalette.tertiary
        case .bloodOxygen:     return AuraPalette.tertiary
        case .bloodPressure:   return AuraSeverity.color(for: 7)
        }
    }

    private var trendIcon: some View {
        let symbol: String
        let color: Color
        switch snapshot.trendDirection {
        case .up:   symbol = "arrow.up.right"; color = AuraPalette.primary
        case .down: symbol = "arrow.down.right"; color = AuraPalette.error
        case .flat: symbol = "minus"; color = AuraPalette.onSurfaceVariant
        }
        return Image(systemName: symbol)
            .font(.caption.bold())
            .foregroundStyle(color)
    }
}

#Preview {
    HStack(spacing: 12) {
        MetricMiniCard(
            snapshot: MockData.metricSnapshots[0],
            sparkline: MockData.stepsSparkline
        )
        MetricMiniCard(
            snapshot: MockData.metricSnapshots[1],
            sparkline: MockData.heartRateSparkline
        )
    }
    .padding()
    .background(AuraPalette.background)
}
