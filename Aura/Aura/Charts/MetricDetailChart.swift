import SwiftUI
import Charts

/// Fullscreen per-metric chart used in HealthMetricDetailView (Phase 1C).
/// `.line` for continuous metrics (heart rate, weight, sleep);
/// `.bar` for cumulative metrics (steps).
struct MetricDetailChart: View {
    enum Style { case line, bar }

    let points: [ChartPoint]
    let style: Style
    var color: Color = AuraPalette.primary
    var height: CGFloat = 240

    var body: some View {
        Chart {
            ForEach(points) { p in
                switch style {
                case .line:
                    LineMark(
                        x: .value("Date", p.date),
                        y: .value("Value", p.value)
                    )
                    .foregroundStyle(color)
                    .lineStyle(StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                    .interpolationMethod(.catmullRom)

                    AreaMark(
                        x: .value("Date", p.date),
                        y: .value("Value", p.value)
                    )
                    .foregroundStyle(
                        LinearGradient(
                            colors: [color.opacity(0.25), color.opacity(0)],
                            startPoint: .top, endPoint: .bottom
                        )
                    )
                    .interpolationMethod(.catmullRom)

                case .bar:
                    BarMark(
                        x: .value("Date", p.date, unit: .day),
                        y: .value("Value", p.value)
                    )
                    .foregroundStyle(color.gradient)
                    .cornerRadius(4)
                }
            }
        }
        .chartXAxis {
            AxisMarks(values: .automatic(desiredCount: 5)) { _ in
                AxisGridLine().foregroundStyle(AuraPalette.outlineVariant.opacity(0.4))
                AxisTick().foregroundStyle(AuraPalette.outlineVariant)
                AxisValueLabel().font(AuraType.monoMicro)
            }
        }
        .chartYAxis {
            AxisMarks(position: .leading, values: .automatic(desiredCount: 4)) { _ in
                AxisGridLine().foregroundStyle(AuraPalette.outlineVariant.opacity(0.3))
                AxisValueLabel().font(AuraType.monoMicro)
            }
        }
        .frame(height: height)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityLabel)
    }

    private var accessibilityLabel: String {
        guard !points.isEmpty else { return "No readings" }
        let lo = points.map(\.value).min() ?? 0
        let hi = points.map(\.value).max() ?? 0
        return "Range from \(Int(lo)) to \(Int(hi))"
    }
}

#Preview("Metric detail chart") {
    VStack(spacing: 16) {
        Text("Steps (bar)").font(AuraType.title3)
        MetricDetailChart(points: MockData.stepsSparkline, style: .bar)

        Text("Heart rate (line)").font(AuraType.title3)
        MetricDetailChart(points: MockData.heartRateSparkline, style: .line, color: AuraSeverity.color(for: 7))

        Text("Sleep (line)").font(AuraType.title3)
        MetricDetailChart(points: MockData.sleepSparkline, style: .line, color: AuraPalette.tertiary)
    }
    .padding()
    .background(AuraPalette.background)
}
