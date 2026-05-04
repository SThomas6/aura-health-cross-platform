import SwiftUI

struct HealthReportView: View {
    enum ReportState { case idle, generating, ready, error }
    @State private var state: ReportState = .idle
    @State private var includeCleared = true

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AuraSpacing.section) {
                hero
                switch state {
                case .idle:       idleBody
                case .generating: generatingBody
                case .ready:      readyBody
                case .error:      errorBody
                }
            }
            .padding(.horizontal, AuraSpacing.screenHorizontal)
            .padding(.vertical, AuraSpacing.md)
        }
        .background(AuraPalette.background.ignoresSafeArea())
        .navigationTitle("Health report")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink {
                    ReportHistoryView()
                } label: {
                    Image(systemName: "clock.arrow.circlepath")
                }
            }
        }
    }

    // MARK: - Hero

    private var hero: some View {
        ZStack(alignment: .leading) {
            HeroGradientBackground(variant: .brand)
            VStack(alignment: .leading, spacing: AuraSpacing.sm) {
                EyebrowLabel("OFFLINE · PDF", color: .white.opacity(0.85))
                Text("Your health, ready to share")
                    .font(AuraType.title2)
                    .foregroundStyle(.white)
                Text("Generate a polished PDF summary of your last 30 days to send to your GP.")
                    .font(AuraType.subheadline)
                    .foregroundStyle(.white.opacity(0.9))
            }
            .padding(AuraSpacing.lg)
        }
        .clipShape(RoundedRectangle(cornerRadius: AuraRadius.xl, style: .continuous))
    }

    // MARK: - States

    private var idleBody: some View {
        VStack(alignment: .leading, spacing: AuraSpacing.sm) {
            InfoCard(symbol: "list.bullet", title: "Chronological journal",
                     message: "Every logged episode in date order, with severity and notes.")
            InfoCard(symbol: "chart.bar.fill", title: "Aggregated summary",
                     message: "Total entries, average severity, and AI-derived themes.",
                     tint: AuraPalette.tertiary)
            InfoCard(symbol: "stethoscope", title: "Ready for your doctor",
                     message: "Print-ready, plain-language formatting.",
                     tint: AuraPalette.secondary)

            ClearedLogsToggleCard(include: $includeCleared, hiddenCount: 0)

            Button { generate() } label: {
                Text("Generate report")
                    .font(AuraType.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .buttonStyle(.borderedProminent)
            .tint(AuraPalette.primary)

            NavigationLink {
                ReportHistoryView()
            } label: {
                Text("View past reports")
                    .font(AuraType.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .buttonStyle(.bordered)
            .tint(AuraPalette.primary)
        }
    }

    private var generatingBody: some View {
        VStack(spacing: 8) {
            ProgressView()
            Text("Building your report…")
                .font(AuraType.subheadline)
                .foregroundStyle(AuraPalette.onSurfaceVariant)
        }
        .frame(maxWidth: .infinity)
        .padding(AuraSpacing.xl)
        .background(
            RoundedRectangle(cornerRadius: AuraRadius.lg, style: .continuous)
                .fill(AuraPalette.surface)
        )
    }

    private var readyBody: some View {
        VStack(alignment: .leading, spacing: AuraSpacing.sm) {
            summaryCard
            ClearedLogsToggleCard(include: $includeCleared, hiddenCount: 0)
            PdfPreview(pageCount: 4)
            HStack(spacing: AuraSpacing.sm) {
                PillButton(symbol: "arrow.clockwise", title: "Regenerate", style: .outlined) {
                    state = .idle
                }
                Spacer()
                PillButton(symbol: "square.and.arrow.up", title: "Share", style: .filled) {
                    // share sheet wired in Phase 4
                }
            }
        }
    }

    private var errorBody: some View {
        VStack(alignment: .leading, spacing: AuraSpacing.sm) {
            HStack(spacing: 6) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(AuraPalette.error)
                Text("Couldn't generate the report")
                    .font(AuraType.headline)
                    .foregroundStyle(AuraPalette.onErrorContainer)
            }
            Text("Something went wrong. Please try again.")
                .font(AuraType.footnote)
                .foregroundStyle(AuraPalette.onErrorContainer)
            Button("Try again") { generate() }
                .buttonStyle(.borderedProminent)
                .tint(AuraPalette.primary)
        }
        .padding(AuraSpacing.md)
        .background(
            RoundedRectangle(cornerRadius: AuraRadius.lg, style: .continuous)
                .fill(AuraPalette.errorContainer.opacity(0.6))
        )
    }

    private var summaryCard: some View {
        HStack(spacing: AuraSpacing.md) {
            metricTile(label: "Entries", value: "\(MockData.symptomLogs.count)")
            metricTile(label: "Avg severity",
                       value: String(format: "%.1f",
                                     MockData.symptomLogs.map { Double($0.severity) }.reduce(0, +)
                                     / Double(max(MockData.symptomLogs.count, 1))))
            metricTile(label: "AI runs", value: "\(MockData.analysisRuns.count)")
        }
    }

    private func metricTile(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value)
                .font(AuraType.monoStatLarge)
                .foregroundStyle(AuraPalette.onSurface)
                .monospacedDigit()
            Text(label)
                .font(AuraType.footnote)
                .foregroundStyle(AuraPalette.onSurfaceVariant)
        }
        .padding(AuraSpacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: AuraRadius.md, style: .continuous)
                .fill(AuraPalette.surfaceContainerLow)
        )
    }

    private func generate() {
        state = .generating
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
            state = .ready
        }
    }
}

private extension AuraPalette {
    static var surfaceContainerLow: Color { surfaceLow }
}
