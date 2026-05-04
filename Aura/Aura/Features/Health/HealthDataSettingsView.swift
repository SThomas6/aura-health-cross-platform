import SwiftUI

/// Apple Health (HealthKit) integration settings, wired to `HealthMetricStore`.
/// Mirrors Android's master toggle / per-category grouping / per-row Grant
/// pattern, but the underlying truth is iOS HealthKit authorization status.
struct HealthDataSettingsView: View {
    @Environment(\.healthMetricStore) private var healthMetricStore

    @State private var includeInAnalysis = true

    private struct Category {
        let title: String
        let metrics: [HealthMetric]
    }

    private let categories: [Category] = [
        Category(title: "Activity", metrics: [.steps, .respiratoryRate]),
        Category(title: "Vitals", metrics: [.heartRate, .bloodOxygen, .bloodPressure]),
        Category(title: "Body", metrics: [.weight, .bodyFat]),
        Category(title: "Sleep", metrics: [.sleep])
    ]

    private var connected: Bool { healthMetricStore.hasGrantedAnyPermission }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AuraSpacing.section) {
                introCard
                masterCard
                metricsCategories
                privacyFooter
            }
            .padding(.horizontal, AuraSpacing.screenHorizontal)
            .padding(.vertical, AuraSpacing.md)
        }
        .background(AuraPalette.background.ignoresSafeArea())
        .navigationTitle("Health data")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var introCard: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Apple Health integration")
                .font(AuraType.title3)
            Text("Aura can read metrics from Apple Health to enrich your AI analyses. Nothing is written back.")
                .font(AuraType.footnote)
                .foregroundStyle(AuraPalette.onSurfaceVariant)
        }
        .padding(AuraSpacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: AuraRadius.md, style: .continuous)
                .fill(AuraPalette.tertiaryContainer.opacity(0.4))
        )
    }

    private var masterCard: some View {
        VStack(alignment: .leading, spacing: AuraSpacing.sm) {
            HStack(spacing: 6) {
                Image(systemName: connected ? "checkmark.seal.fill" : "xmark.seal.fill")
                    .foregroundStyle(connected ? AuraPalette.primary : AuraPalette.onSurfaceVariant)
                Text(connected ? "Apple Health is linked" : "Not linked yet")
                    .font(AuraType.headline)
                Spacer()
                Button(connected ? "Refresh" : "Connect") {
                    Task { await healthMetricStore.connect() }
                }
                .font(AuraType.footnote)
                .foregroundStyle(AuraPalette.primary)
            }
            Toggle("Include in AI analyses", isOn: $includeInAnalysis)
                .tint(AuraPalette.primary)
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

    private var metricsCategories: some View {
        VStack(alignment: .leading, spacing: AuraSpacing.sm) {
            HStack {
                Text("Metrics")
                    .font(AuraType.title3)
                Spacer()
                Button(allEnabled ? "Deselect all" : "Select all") {
                    Task {
                        if allEnabled {
                            for m in HealthMetric.allCases {
                                await healthMetricStore.setEnabled(m, false)
                            }
                        } else {
                            for m in HealthMetric.allCases {
                                await healthMetricStore.setEnabled(m, true)
                            }
                        }
                    }
                }
                .font(AuraType.footnote)
                .foregroundStyle(AuraPalette.primary)
            }
            ForEach(categories, id: \.title) { cat in
                VStack(alignment: .leading, spacing: 4) {
                    Text(cat.title)
                        .font(AuraType.footnote)
                        .foregroundStyle(AuraPalette.onSurfaceVariant)
                    VStack(spacing: 0) {
                        ForEach(cat.metrics) { m in
                            metricRow(m)
                            if m != cat.metrics.last {
                                Divider().padding(.leading, 44)
                            }
                        }
                    }
                    .background(
                        RoundedRectangle(cornerRadius: AuraRadius.md, style: .continuous)
                            .fill(AuraPalette.surface)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: AuraRadius.md, style: .continuous)
                            .strokeBorder(AuraPalette.outlineVariant.opacity(0.5), lineWidth: 0.5)
                    )
                }
            }
        }
    }

    private func metricRow(_ m: HealthMetric) -> some View {
        let isEnabled = healthMetricStore.enabledMetrics.contains(m)
        return HStack(spacing: AuraSpacing.sm) {
            Image(systemName: m.symbolName)
                .foregroundStyle(AuraPalette.primary)
                .frame(width: 24)
            VStack(alignment: .leading, spacing: 2) {
                Text(m.displayName)
                    .font(AuraType.body)
                Text(rowSubtitle(m, isEnabled: isEnabled))
                    .font(AuraType.caption)
                    .foregroundStyle(AuraPalette.onSurfaceVariant)
            }
            Spacer()
            Toggle("", isOn: Binding(
                get: { isEnabled },
                set: { on in
                    Task { await healthMetricStore.setEnabled(m, on) }
                }
            ))
            .labelsHidden()
            .tint(AuraPalette.primary)
        }
        .padding(AuraSpacing.md)
    }

    private func rowSubtitle(_ m: HealthMetric, isEnabled: Bool) -> String {
        if !isEnabled { return "Off" }
        if let _ = healthMetricStore.snapshots.first(where: { $0.metric == m }) {
            return "Reading from Apple Health"
        }
        return "Enabled — no data yet"
    }

    private var allEnabled: Bool {
        healthMetricStore.enabledMetrics.count == HealthMetric.allCases.count
    }

    private var privacyFooter: some View {
        Text("Permissions can be revoked any time from the Health app → Apps → Aura. Aura only reads — it never writes back.")
            .font(AuraType.caption)
            .foregroundStyle(AuraPalette.onSurfaceVariant)
            .multilineTextAlignment(.leading)
            .padding(.horizontal, 4)
    }
}
