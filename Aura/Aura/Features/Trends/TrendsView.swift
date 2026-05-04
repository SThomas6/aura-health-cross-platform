import SwiftUI

struct TrendsView: View {
    @State private var range: ChartTimeRange = .week
    @State private var symptomFilter: String = "All symptoms"
    @State private var enabledOverlays: Set<OverlayKind> = []
    @State private var windowOffset: Int = 0

    enum OverlayKind: Hashable, CaseIterable, Identifiable {
        case humidity, temperature, pressure, aqi, sleep
        var id: Self { self }
        var label: String {
            switch self {
            case .humidity: "Humidity"
            case .temperature: "Temperature"
            case .pressure: "Pressure"
            case .aqi: "AQI"
            case .sleep: "Sleep"
            }
        }
    }

    private var displayedSeries: [ChartSeries] {
        var s = [MockData.severityTrendSeries]
        if enabledOverlays.contains(.humidity) { s.append(MockData.humidityOverlay) }
        if enabledOverlays.contains(.sleep)    { s.append(MockData.sleepOverlay) }
        return s
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AuraSpacing.section) {
                header

                rangeSegmented

                windowNav

                symptomPicker

                overlaysDropdown

                chartCard

                LegendCard(series: displayedSeries)
            }
            .padding(.horizontal, AuraSpacing.screenHorizontal)
            .padding(.vertical, AuraSpacing.md)
        }
        .background(AuraPalette.background.ignoresSafeArea())
        .navigationTitle("Trends")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Pieces

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Spot correlations")
                .font(AuraType.title2)
                .foregroundStyle(AuraPalette.onBackground)
            Text("Overlay environmental and health metrics on top of your severity over time.")
                .font(AuraType.subheadline)
                .foregroundStyle(AuraPalette.onSurfaceVariant)
        }
    }

    private var rangeSegmented: some View {
        Picker("Range", selection: $range) {
            Text("Day").tag(ChartTimeRange.day)
            Text("Week").tag(ChartTimeRange.week)
            Text("Month").tag(ChartTimeRange.month)
            Text("6m").tag(ChartTimeRange.sixMonths)
            Text("Year").tag(ChartTimeRange.year)
        }
        .pickerStyle(.segmented)
    }

    private var windowNav: some View {
        HStack(spacing: 6) {
            Button { windowOffset -= 1 } label: {
                Image(systemName: "chevron.left")
            }
            Spacer()
            Text(windowLabel)
                .font(AuraType.monoBody)
                .foregroundStyle(AuraPalette.onSurface)
            Spacer()
            Button { windowOffset = min(0, windowOffset + 1) } label: {
                Image(systemName: "chevron.right")
            }
            .disabled(windowOffset == 0)
            if windowOffset != 0 {
                Button("Today") { windowOffset = 0 }
                    .font(AuraType.footnote)
            }
        }
        .padding(.vertical, 4)
    }

    private var symptomPicker: some View {
        HStack {
            Text("Symptom")
                .font(AuraType.footnote)
                .foregroundStyle(AuraPalette.onSurfaceVariant)
            Spacer()
            Menu {
                Button("All symptoms") { symptomFilter = "All symptoms" }
                ForEach(uniqueSymptoms, id: \.self) { s in
                    Button("\(s) (\(countFor(s)))") { symptomFilter = s }
                }
            } label: {
                HStack(spacing: 4) {
                    Text(symptomFilter)
                        .font(AuraType.body)
                        .foregroundStyle(AuraPalette.onSurface)
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.caption.bold())
                        .foregroundStyle(AuraPalette.onSurfaceVariant)
                }
            }
        }
        .padding(AuraSpacing.md)
        .background(
            RoundedRectangle(cornerRadius: AuraRadius.md, style: .continuous)
                .fill(AuraPalette.surfaceVariant.opacity(0.45))
        )
    }

    private var overlaysDropdown: some View {
        HStack {
            Text("Add overlays")
                .font(AuraType.footnote)
                .foregroundStyle(AuraPalette.onSurfaceVariant)
            Spacer()
            Menu {
                ForEach(OverlayKind.allCases) { o in
                    Button {
                        if enabledOverlays.contains(o) { enabledOverlays.remove(o) }
                        else { enabledOverlays.insert(o) }
                    } label: {
                        Label(o.label,
                              systemImage: enabledOverlays.contains(o) ? "checkmark" : "")
                    }
                }
                if !enabledOverlays.isEmpty {
                    Divider()
                    Button("Clear all", role: .destructive) {
                        enabledOverlays.removeAll()
                    }
                }
            } label: {
                HStack(spacing: 4) {
                    Text(overlaysSummary)
                        .font(AuraType.body)
                        .foregroundStyle(AuraPalette.onSurface)
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.caption.bold())
                        .foregroundStyle(AuraPalette.onSurfaceVariant)
                }
            }
        }
        .padding(AuraSpacing.md)
        .background(
            RoundedRectangle(cornerRadius: AuraRadius.md, style: .continuous)
                .fill(AuraPalette.surfaceVariant.opacity(0.45))
        )
    }

    private var chartCard: some View {
        VStack(spacing: AuraSpacing.sm) {
            if displayedSeries.flatMap(\.points).isEmpty {
                EmptyChartState(
                    title: "Log your first symptom from Home to unlock the chart.",
                    message: "Trends light up once you have a few days of data.",
                    symbol: "chart.xyaxis.line"
                )
            } else {
                TrendsLineChart(series: displayedSeries)
                AxisTimeLabels(
                    dates: displayedSeries.first?.points.map(\.date) ?? [],
                    range: range
                )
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

    private var uniqueSymptoms: [String] {
        Array(Set(MockData.symptomLogs.map(\.symptomName))).sorted()
    }
    private func countFor(_ symptom: String) -> Int {
        MockData.symptomLogs.filter { $0.symptomName == symptom }.count
    }

    private var overlaysSummary: String {
        let labels = enabledOverlays.map(\.label).sorted()
        switch labels.count {
        case 0: return "None"
        case 1: return labels[0]
        case 2: return labels.joined(separator: ", ")
        default: return "\(labels[0]), \(labels[1]) +\(labels.count - 2) more"
        }
    }

    private var windowLabel: String {
        let now = Date()
        let cal = Calendar.current
        switch range {
        case .day:
            let d = cal.date(byAdding: .day, value: windowOffset, to: now) ?? now
            let f = DateFormatter(); f.dateFormat = "EEE d MMM"
            return f.string(from: d)
        case .week:
            let d = cal.date(byAdding: .weekOfYear, value: windowOffset, to: now) ?? now
            let start = cal.date(byAdding: .day, value: -6, to: d) ?? d
            let f = DateFormatter(); f.dateFormat = "d MMM"
            return "\(f.string(from: start)) – \(f.string(from: d))"
        case .month:
            let d = cal.date(byAdding: .month, value: windowOffset, to: now) ?? now
            let f = DateFormatter(); f.dateFormat = "MMMM yyyy"
            return f.string(from: d)
        case .sixMonths:
            let d = cal.date(byAdding: .month, value: windowOffset * 6, to: now) ?? now
            let start = cal.date(byAdding: .month, value: -5, to: d) ?? d
            let f = DateFormatter(); f.dateFormat = "MMM yyyy"
            return "\(f.string(from: start)) – \(f.string(from: d))"
        case .year:
            let d = cal.date(byAdding: .year, value: windowOffset, to: now) ?? now
            let f = DateFormatter(); f.dateFormat = "yyyy"
            return f.string(from: d)
        }
    }
}
