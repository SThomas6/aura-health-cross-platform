import SwiftUI

struct HealthMetricDetailView: View {
    let metric: HealthMetric
    @State private var range: Range = .week

    enum Range: String, CaseIterable, Identifiable {
        case day = "Day", week = "Week", month = "Month", year = "Year"
        var id: String { rawValue }
    }

    private var points: [ChartPoint] {
        switch metric {
        case .steps: return MockData.stepsSparkline
        case .heartRate: return MockData.heartRateSparkline
        case .sleep: return MockData.sleepSparkline
        default: return MockData.stepsSparkline
        }
    }

    private var chartStyle: MetricDetailChart.Style {
        switch metric {
        case .steps: return .bar
        default: return .line
        }
    }

    private var tint: Color {
        switch metric {
        case .heartRate: return AuraSeverity.color(for: 8)
        case .sleep: return AuraPalette.tertiary
        default: return AuraPalette.primary
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AuraSpacing.section) {
                Picker("Range", selection: $range) {
                    ForEach(Range.allCases) { r in Text(r.rawValue).tag(r) }
                }
                .pickerStyle(.segmented)

                chartCard

                summaryCard
            }
            .padding(.horizontal, AuraSpacing.screenHorizontal)
            .padding(.vertical, AuraSpacing.md)
        }
        .background(AuraPalette.background.ignoresSafeArea())
        .navigationTitle(metric.displayName)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var chartCard: some View {
        VStack(alignment: .leading, spacing: AuraSpacing.sm) {
            HStack(alignment: .lastTextBaseline, spacing: 6) {
                Text(latestText)
                    .font(.system(size: 38, weight: .bold, design: .monospaced))
                    .foregroundStyle(tint)
                Text(metric.unit)
                    .font(AuraType.headline)
                    .foregroundStyle(AuraPalette.onSurfaceVariant)
                Spacer()
                EyebrowLabel("LATEST")
            }
            if points.isEmpty {
                EmptyChartState(
                    title: "No readings",
                    message: "Connect Apple Health to populate this chart.",
                    symbol: metric.symbolName
                )
            } else {
                MetricDetailChart(points: points, style: chartStyle, color: tint)
                Text("X-axis: time · Y-axis: \(metric.unit) · Tap and hold to inspect")
                    .font(AuraType.caption)
                    .foregroundStyle(AuraPalette.onSurfaceVariant)
            }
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

    private var summaryCard: some View {
        VStack(alignment: .leading, spacing: AuraSpacing.sm) {
            Text("Range statistics")
                .font(AuraType.title3)
            if points.isEmpty {
                Text("No readings in this range yet.")
                    .font(AuraType.subheadline)
                    .foregroundStyle(AuraPalette.onSurfaceVariant)
            } else {
                if showsTotal {
                    StatRow(label: "Total", value: format(points.map(\.value).reduce(0, +)))
                }
                StatRow(label: "Average", value: format(points.map(\.value).reduce(0, +) / Double(points.count)))
                StatRow(label: "Maximum", value: format(points.map(\.value).max() ?? 0))
                StatRow(label: "Minimum", value: format(points.map(\.value).min() ?? 0))
                StatRow(label: "Latest", value: format(points.last?.value ?? 0))
            }
        }
        .padding(AuraSpacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: AuraRadius.lg, style: .continuous)
                .fill(AuraPalette.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: AuraRadius.lg, style: .continuous)
                .strokeBorder(AuraPalette.outlineVariant.opacity(0.5), lineWidth: 0.5)
        )
    }

    private var showsTotal: Bool {
        // Cumulative metrics (steps) have meaningful totals.
        metric == .steps
    }

    private var latestText: String {
        guard let v = points.last?.value else { return "—" }
        return format(v)
    }

    private func format(_ v: Double) -> String {
        if v == floor(v) { return String(Int(v)) }
        return String(format: "%.1f", v)
    }
}

private struct StatRow: View {
    let label: String
    let value: String
    var body: some View {
        HStack {
            Text(label)
                .font(AuraType.subheadline)
                .foregroundStyle(AuraPalette.onSurfaceVariant)
            Spacer()
            Text(value)
                .font(AuraType.monoBody)
                .foregroundStyle(AuraPalette.onSurface)
                .monospacedDigit()
        }
        .padding(.vertical, 6)
    }
}
