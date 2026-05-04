import SwiftUI
import Charts

/// 7-day single-series sparkline used inside `MetricMiniCard` on Home.
/// No axis labels; smooth interpolation; minimal chrome.
struct MetricSparkline: View {
    let points: [ChartPoint]
    var color: Color = AuraPalette.primary
    var height: CGFloat = 48
    var showsArea: Bool = true

    var body: some View {
        Chart(points) { p in
            if showsArea {
                AreaMark(
                    x: .value("Date", p.date),
                    y: .value("Value", p.value)
                )
                .foregroundStyle(
                    LinearGradient(
                        colors: [color.opacity(0.35), color.opacity(0.0)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .interpolationMethod(.catmullRom)
            }
            LineMark(
                x: .value("Date", p.date),
                y: .value("Value", p.value)
            )
            .foregroundStyle(color)
            .lineStyle(StrokeStyle(lineWidth: 1.5, lineCap: .round))
            .interpolationMethod(.catmullRom)
        }
        .chartXAxis(.hidden)
        .chartYAxis(.hidden)
        .frame(height: height)
        .accessibilityHidden(true)
    }
}

#Preview {
    VStack(spacing: 16) {
        MetricSparkline(points: MockData.stepsSparkline, color: AuraPalette.primary)
            .padding()
            .background(AuraPalette.surface)
            .clipShape(RoundedRectangle(cornerRadius: 12))

        MetricSparkline(points: MockData.heartRateSparkline, color: AuraSeverity.color(for: 8), height: 60)
            .padding()
            .background(AuraPalette.surface)
            .clipShape(RoundedRectangle(cornerRadius: 12))

        MetricSparkline(points: MockData.sleepSparkline, color: AuraPalette.tertiary, showsArea: false)
            .padding()
            .background(AuraPalette.surface)
            .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    .padding()
    .background(AuraPalette.background)
}
