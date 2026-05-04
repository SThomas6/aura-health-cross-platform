import SwiftUI

/// Apple Health (HealthKit) integration settings — extracted from
/// SettingsView and rebuilt to match Android's master toggle / per-category
/// grouping / per-row Grant pattern.
struct HealthDataSettingsView: View {
    @State private var connected = true
    @State private var includeInAnalysis = true
    @State private var enabled: Set<HealthMetric> = [.steps, .heartRate, .sleep]
    @State private var granted: Set<HealthMetric> = [.steps, .heartRate, .sleep]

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
                Image(systemName: connected ? "checkmark.seal.fill" : "exclamationmark.seal")
                    .foregroundStyle(connected ? AuraPalette.primary : AuraPalette.onSurfaceVariant)
                Text(connected ? "Apple Health is linked" : "Not linked yet")
                    .font(AuraType.headline)
                Spacer()
                Button(connected ? "Disconnect" : "Connect") {
                    connected.toggle()
                }
                .font(AuraType.footnote)
                .foregroundStyle(connected ? AuraPalette.error : AuraPalette.primary)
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
                    if allEnabled { enabled.removeAll() }
                    else { enabled = Set(HealthMetric.allCases) }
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
        HStack(spacing: AuraSpacing.sm) {
            Image(systemName: m.symbolName)
                .foregroundStyle(AuraPalette.primary)
                .frame(width: 24)
            VStack(alignment: .leading, spacing: 2) {
                Text(m.displayName)
                    .font(AuraType.body)
                Text(rowSubtitle(m))
                    .font(AuraType.caption)
                    .foregroundStyle(AuraPalette.onSurfaceVariant)
            }
            Spacer()
            if enabled.contains(m) && !granted.contains(m) {
                Button("Grant") {
                    granted.insert(m)
                }
                .font(AuraType.footnote)
                .foregroundStyle(AuraPalette.primary)
            }
            Toggle("", isOn: Binding(
                get: { enabled.contains(m) },
                set: { on in
                    if on { enabled.insert(m) } else { enabled.remove(m) }
                }
            ))
            .labelsHidden()
            .tint(AuraPalette.primary)
        }
        .padding(AuraSpacing.md)
    }

    private func rowSubtitle(_ m: HealthMetric) -> String {
        if !enabled.contains(m) { return "Off" }
        if !granted.contains(m) { return "Tap Grant to allow access" }
        return "Reading from Apple Health"
    }

    private var allEnabled: Bool {
        enabled.count == HealthMetric.allCases.count
    }

    private var privacyFooter: some View {
        Text("Permissions can be revoked any time from the Health app. Aura only reads — it never writes back.")
            .font(AuraType.caption)
            .foregroundStyle(AuraPalette.onSurfaceVariant)
            .multilineTextAlignment(.leading)
            .padding(.horizontal, 4)
    }
}
