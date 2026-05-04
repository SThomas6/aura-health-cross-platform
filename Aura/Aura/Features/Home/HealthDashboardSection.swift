import SwiftUI

/// Collapsible "Health data" section with a horizontal scroller of
/// `MetricMiniCard`s. Mirrors Android's `HealthDashboardSection`.
struct HealthDashboardSection: View {
    let snapshots: [HealthMetricSnapshot]
    let sparkline: (HealthMetric) -> [ChartPoint]
    let onMetricTap: (HealthMetric) -> Void

    @State private var expanded: Bool = true

    var body: some View {
        VStack(alignment: .leading, spacing: AuraSpacing.sm) {
            Button {
                withAnimation(.snappy(duration: 0.25)) {
                    expanded.toggle()
                }
            } label: {
                HStack {
                    Text("Health data")
                        .font(AuraType.title3)
                        .foregroundStyle(AuraPalette.onBackground)
                    Spacer()
                    HStack(spacing: 6) {
                        EyebrowLabel("7 DAYS")
                        Text("·")
                            .foregroundStyle(AuraPalette.onSurfaceVariant)
                        Text("\(snapshots.count) METRICS")
                            .font(AuraType.monoEyebrow)
                            .tracking(0.8)
                            .foregroundStyle(AuraPalette.onSurfaceVariant)
                        Image(systemName: "chevron.down")
                            .font(.footnote.bold())
                            .foregroundStyle(AuraPalette.onSurfaceVariant)
                            .rotationEffect(.degrees(expanded ? 0 : -90))
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if expanded {
                if snapshots.isEmpty {
                    Text("No metrics enabled. Turn them on in Settings → Health data.")
                        .font(AuraType.footnote)
                        .foregroundStyle(AuraPalette.onSurfaceVariant)
                        .padding(AuraSpacing.md)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: AuraRadius.lg, style: .continuous)
                                .fill(AuraPalette.surface)
                        )
                } else {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: AuraSpacing.sm) {
                            ForEach(snapshots) { snap in
                                Button { onMetricTap(snap.metric) } label: {
                                    MetricMiniCard(
                                        snapshot: snap,
                                        sparkline: sparkline(snap.metric)
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 2)
                    }
                    .scrollClipDisabled()
                }
            }
        }
    }
}

#Preview {
    HealthDashboardSection(
        snapshots: MockData.metricSnapshots,
        sparkline: { metric in
            switch metric {
            case .steps: return MockData.stepsSparkline
            case .heartRate: return MockData.heartRateSparkline
            case .sleep: return MockData.sleepSparkline
            default: return MockData.stepsSparkline
            }
        },
        onMetricTap: { _ in }
    )
    .padding()
    .background(AuraPalette.background)
}
