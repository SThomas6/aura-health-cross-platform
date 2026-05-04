import SwiftUI
import Charts

/// Multi-series line chart used on the Trends tab + Home preview.
/// Each series gets its own colour; values are normalised against the
/// series' own min/max so different units coexist on one Y axis.
struct TrendsLineChart: View {
    let series: [ChartSeries]
    var height: CGFloat = 240
    var showsAxes: Bool = true

    var body: some View {
        Chart {
            ForEach(series) { s in
                ForEach(s.points) { p in
                    LineMark(
                        x: .value("Date", p.date),
                        y: .value(s.name, normalised(p.value, in: s)),
                        series: .value("Series", s.name)
                    )
                    .foregroundStyle(s.color)
                    .lineStyle(StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                    .interpolationMethod(.catmullRom)
                }
            }
        }
        .chartYScale(domain: 0...1)
        .chartYAxis(showsAxes ? .automatic : .hidden)
        .chartXAxis(showsAxes ? .automatic : .hidden)
        .chartLegend(.hidden)
        .frame(height: height)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityLabel)
    }

    private func normalised(_ value: Double, in series: ChartSeries) -> Double {
        let lo = series.minValue
        let hi = series.maxValue
        if hi == lo { return 0.5 }
        return (value - lo) / (hi - lo)
    }

    private var accessibilityLabel: String {
        if series.isEmpty { return "Empty trends chart" }
        return series.map { "\($0.name) \($0.rangeText)" }.joined(separator: "; ")
    }
}

#Preview("Trends line chart") {
    VStack(spacing: 16) {
        TrendsLineChart(series: [
            MockData.severityTrendSeries,
            MockData.humidityOverlay,
            MockData.sleepOverlay
        ])
        .padding()
        .background(AuraPalette.surface)
        .clipShape(RoundedRectangle(cornerRadius: 16))

        TrendsLineChart(series: [MockData.severityTrendSeries], height: 140, showsAxes: false)
            .padding()
            .background(AuraPalette.surface)
            .clipShape(RoundedRectangle(cornerRadius: 16))
    }
    .padding()
    .background(AuraPalette.background)
}
