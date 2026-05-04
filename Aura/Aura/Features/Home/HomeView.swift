import SwiftUI

struct HomeView: View {
    @Environment(\.navigation) private var navigation
    @Environment(\.symptomStore) private var symptomStore

    @State private var profile = MockData.userProfile
    @State private var metrics = MockData.metricSnapshots
    @State private var showLogSheet = false

    private var logs: [SymptomLog] { symptomStore.logs }

    private var entriesThisWeek: Int {
        let cutoff = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        return logs.filter { $0.startAt >= cutoff }.count
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AuraSpacing.section) {
                greetingRow
                heroCard
                InsightsDashboard(logs: logs)
                TrendPreviewCard(
                    series: MockData.severityTrendSeries,
                    action: {} // pushed in Trends rebuild
                )
                HealthDashboardSection(
                    snapshots: metrics,
                    sparkline: sparkline(for:),
                    onMetricTap: { _ in }
                )
                quickActions
                recentSymptoms
            }
            .padding(.horizontal, AuraSpacing.screenHorizontal)
            .padding(.top, AuraSpacing.xs)
            .padding(.bottom, AuraSpacing.xxl)
        }
        .background(AuraPalette.background.ignoresSafeArea())
        .navigationTitle("Aura")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink {
                    SettingsView()
                } label: {
                    Image(systemName: "gearshape")
                }
            }
        }
        .sheet(isPresented: $showLogSheet) {
            NavigationStack { LogSymptomView() }
        }
    }

    // MARK: - Greeting row

    private var greetingRow: some View {
        HStack(spacing: AuraSpacing.sm) {
            ZStack {
                Circle()
                    .fill(AuraPalette.primary.opacity(0.18))
                Image(systemName: "sparkles")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(AuraPalette.primary)
            }
            .frame(width: 40, height: 40)

            VStack(alignment: .leading, spacing: 0) {
                EyebrowLabel("AURA HEALTH")
                Text("Your daily check-in")
                    .font(AuraType.title3)
                    .foregroundStyle(AuraPalette.onBackground)
            }
            Spacer()
        }
    }

    // MARK: - Hero card

    private var heroCard: some View {
        ZStack(alignment: .leading) {
            HeroGradientBackground(variant: .brand)
            VStack(alignment: .leading, spacing: AuraSpacing.sm) {
                EyebrowLabel("THIS WEEK", color: .white.opacity(0.85))
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text("\(entriesThisWeek)")
                        .font(.system(size: 44, weight: .bold, design: .monospaced))
                        .foregroundStyle(.white)
                        .monospacedDigit()
                    Text(entriesThisWeek == 1 ? "entry" : "entries")
                        .font(AuraType.headline)
                        .foregroundStyle(.white.opacity(0.9))
                }
                Text("Quick check-ins keep your AI insights accurate.")
                    .font(AuraType.subheadline)
                    .foregroundStyle(.white.opacity(0.85))
                PillButton(symbol: "plus", title: "Log", style: .white) {
                    showLogSheet = true
                }
                .padding(.top, AuraSpacing.xs)
            }
            .padding(AuraSpacing.lg)
        }
        .clipShape(RoundedRectangle(cornerRadius: AuraRadius.xl, style: .continuous))
    }

    // MARK: - Quick actions

    private var quickActions: some View {
        VStack(alignment: .leading, spacing: AuraSpacing.sm) {
            Text("Quick actions")
                .font(AuraType.title3)
                .foregroundStyle(AuraPalette.onBackground)

            VStack(spacing: 1) {
                Button { navigation.switchToSymptoms() } label: {
                    IconTileRow(symbol: "list.bullet.clipboard.fill",
                                title: "View history",
                                subtitle: "All logged episodes")
                }
                .buttonStyle(.plain)

                Divider().padding(.leading, 76)

                NavigationLink {
                    MedicationListView()
                } label: {
                    IconTileRow(symbol: "pills.fill",
                                title: "Medication reminders",
                                subtitle: "\(MockData.medications.filter(\.enabled).count) active",
                                tint: AuraPalette.tertiary)
                }
                .buttonStyle(.plain)

                Divider().padding(.leading, 76)

                NavigationLink {
                    HealthReportView()
                } label: {
                    IconTileRow(symbol: "doc.text.fill",
                                title: "Generate health report",
                                subtitle: "PDF for your GP",
                                tint: AuraPalette.secondary)
                }
                .buttonStyle(.plain)

                Divider().padding(.leading, 76)

                NavigationLink {
                    SettingsView()
                } label: {
                    IconTileRow(symbol: "gearshape.fill",
                                title: "Settings",
                                tint: AuraPalette.onSurfaceVariant)
                }
                .buttonStyle(.plain)
            }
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

    // MARK: - Recent symptoms

    private var recentSymptoms: some View {
        VStack(alignment: .leading, spacing: AuraSpacing.sm) {
            HStack {
                Text("Recent")
                    .font(AuraType.title3)
                    .foregroundStyle(AuraPalette.onBackground)
                Spacer()
                Button("See all") { navigation.switchToSymptoms() }
                    .font(AuraType.footnote)
                    .foregroundStyle(AuraPalette.primary)
            }

            if logs.isEmpty {
                EmptyChartState(
                    title: "No symptoms logged yet",
                    message: "Tap Log above to start your first entry.",
                    symbol: "sparkles"
                )
                .padding(AuraSpacing.md)
                .background(
                    RoundedRectangle(cornerRadius: AuraRadius.lg, style: .continuous)
                        .fill(AuraPalette.surface)
                )
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(logs.prefix(3).enumerated()), id: \.element.id) { index, log in
                        Button {
                            navigation.openSymptom(log)
                        } label: {
                            RecentLogRow(log: log)
                        }
                        .buttonStyle(.plain)
                        if index < min(2, logs.count - 1) {
                            Divider().padding(.leading, AuraSpacing.md)
                        }
                    }
                }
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
    }

    // MARK: - Helpers

    private func sparkline(for metric: HealthMetric) -> [ChartPoint] {
        switch metric {
        case .steps: return MockData.stepsSparkline
        case .heartRate: return MockData.heartRateSparkline
        case .sleep: return MockData.sleepSparkline
        default: return MockData.stepsSparkline
        }
    }
}

/// Row for the "Recent" section on Home — severity-edge stripe + name +
/// mono timestamp + SeverityPill.
private struct RecentLogRow: View {
    let log: SymptomLog

    var body: some View {
        HStack(alignment: .center, spacing: AuraSpacing.sm) {
            RoundedRectangle(cornerRadius: 2)
                .fill(AuraSeverity.color(for: log.severity))
                .frame(width: 4, height: 36)
            VStack(alignment: .leading, spacing: 2) {
                Text(log.symptomName)
                    .font(AuraType.headline)
                    .foregroundStyle(AuraPalette.onSurface)
                MonoText(timeText, font: AuraType.monoFootnote, color: AuraPalette.onSurfaceVariant)
            }
            Spacer()
            SeverityPill(severity: log.severity, compact: true)
            Image(systemName: "chevron.right")
                .font(.caption.bold())
                .foregroundStyle(AuraPalette.onSurfaceVariant)
        }
        .padding(.horizontal, AuraSpacing.md)
        .padding(.vertical, AuraSpacing.sm)
        .contentShape(Rectangle())
    }

    private var timeText: String {
        let f = DateFormatter()
        f.dateFormat = "d MMM · HH:mm"
        return f.string(from: log.startAt) + (log.isOngoing ? " · ongoing" : "")
    }
}

#Preview {
    NavigationStack { HomeView() }
        .environment(\.navigation, NavigationCoordinator())
}
