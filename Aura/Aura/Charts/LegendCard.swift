import SwiftUI

/// Per-series legend rendered below the Trends chart. Each row:
///   ● Series name        12.4 – 28.6 %    [SYMPTOM]
struct LegendCard: View {
    let series: [ChartSeries]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(series.enumerated()), id: \.element.id) { index, s in
                HStack(spacing: 10) {
                    Circle()
                        .fill(s.color)
                        .frame(width: 10, height: 10)
                    Text(s.name)
                        .font(AuraType.subheadline.weight(.medium))
                        .foregroundStyle(AuraPalette.onSurface)
                    Spacer()
                    Text(s.rangeText)
                        .font(AuraType.monoFootnote)
                        .foregroundStyle(AuraPalette.onSurfaceVariant)
                    AssistKindBadge(kind: s.kind)
                }
                .padding(.vertical, 10)
                if index < series.count - 1 {
                    Divider()
                }
            }
        }
        .padding(.horizontal, AuraSpacing.md)
        .background(
            RoundedRectangle(cornerRadius: AuraRadius.lg, style: .continuous)
                .fill(AuraPalette.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: AuraRadius.lg, style: .continuous)
                .strokeBorder(AuraPalette.outlineVariant.opacity(0.5), lineWidth: 0.5)
        )
    }
}

private struct AssistKindBadge: View {
    let kind: ChartSeriesKind

    var body: some View {
        Text(kind.assistLabel)
            .font(AuraType.monoMicro)
            .tracking(0.6)
            .foregroundStyle(kind.assistColor)
            .padding(.horizontal, 6)
            .padding(.vertical, 3)
            .background(Capsule().fill(kind.assistColor.opacity(0.15)))
    }
}

#Preview {
    LegendCard(series: [
        MockData.severityTrendSeries,
        MockData.humidityOverlay,
        MockData.sleepOverlay
    ])
    .padding()
    .background(AuraPalette.background)
}
