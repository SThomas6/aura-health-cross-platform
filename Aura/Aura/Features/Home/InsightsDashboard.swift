import SwiftUI

/// "Insights" Card — the first content block on Home below the hero.
/// Severity ring on the left + two stat blocks; below: a 7-day bar chart.
/// Mirrors Android's `InsightsDashboard` Composable.
struct InsightsDashboard: View {
    let logs: [SymptomLog]

    private var lastSevenDays: [SymptomLog] {
        let cutoff = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        return logs.filter { $0.startAt >= cutoff }
    }

    private var averageSeverity: Double? {
        guard !lastSevenDays.isEmpty else { return nil }
        let total = lastSevenDays.reduce(0) { $0 + $1.severity }
        return Double(total) / Double(lastSevenDays.count)
    }

    private var topSymptom: (name: String, count: Int)? {
        let counts = Dictionary(grouping: lastSevenDays, by: \.symptomName).mapValues(\.count)
        return counts.max(by: { $0.value < $1.value }).map { ($0.key, $0.value) }
    }

    /// 7 day-buckets, oldest-first.
    private var dailyCounts: [Int] {
        let cal = Calendar.current
        return (0..<7).map { offset in
            let day = cal.date(byAdding: .day, value: -(6 - offset), to: Date()) ?? Date()
            return logs.filter { cal.isDate($0.startAt, inSameDayAs: day) }.count
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: AuraSpacing.md) {
            HStack(alignment: .firstTextBaseline) {
                Text("Insights")
                    .font(AuraType.title3)
                    .foregroundStyle(AuraPalette.onSurface)
                Spacer()
                EyebrowLabel("7 DAYS")
            }

            HStack(alignment: .center, spacing: AuraSpacing.lg) {
                SeverityRingView(average: averageSeverity)
                VStack(spacing: AuraSpacing.sm) {
                    StatBlock(
                        symbol: "chart.bar.fill",
                        label: "Total",
                        value: "\(lastSevenDays.count)",
                        helper: "entries"
                    )
                    StatBlock(
                        symbol: "waveform.path.ecg",
                        label: "Top symptom",
                        value: topSymptom?.name ?? "—",
                        helper: topSymptom.map { "\($0.count)x" } ?? ""
                    )
                }
            }

            Divider().padding(.vertical, 2)

            HStack {
                EyebrowLabel("LAST 7 DAYS")
                Spacer()
                MonoText("\(dailyCounts.reduce(0, +))",
                         font: AuraType.monoFootnote,
                         color: AuraPalette.onSurfaceVariant)
            }

            VStack(spacing: 8) {
                SevenDayBarChart(counts: dailyCounts)
                TrendLabelsRow()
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
}

private struct StatBlock: View {
    let symbol: String
    let label: String
    let value: String
    let helper: String

    var body: some View {
        HStack(spacing: AuraSpacing.sm) {
            ZStack {
                RoundedRectangle(cornerRadius: AuraRadius.sm, style: .continuous)
                    .fill(AuraPalette.primary.opacity(0.12))
                Image(systemName: symbol)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(AuraPalette.primary)
            }
            .frame(width: 36, height: 36)

            VStack(alignment: .leading, spacing: 0) {
                Text(label)
                    .font(AuraType.footnote)
                    .foregroundStyle(AuraPalette.onSurfaceVariant)
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(value)
                        .font(AuraType.headline)
                        .foregroundStyle(AuraPalette.onSurface)
                        .lineLimit(1)
                    if !helper.isEmpty {
                        MonoText(helper, font: AuraType.monoFootnote, color: AuraPalette.onSurfaceVariant)
                    }
                }
            }
            Spacer(minLength: 0)
        }
    }
}

#Preview {
    InsightsDashboard(logs: MockData.symptomLogs)
        .padding()
        .background(AuraPalette.background)
}
