import SwiftUI

struct AnalysisHistoryView: View {
    @Environment(\.navigation) private var navigation
    @Environment(\.analysisStore) private var analysisStore

    private var runs: [AnalysisRun] { analysisStore.runs }

    var body: some View {
        Group {
            if runs.isEmpty {
                VStack(spacing: AuraSpacing.lg) {
                    EmptyChartState(
                        title: "No analyses yet",
                        message: "Run your first AI analysis to spot patterns in your recent symptoms and health data.",
                        symbol: "sparkles",
                        ctaTitle: "Run analysis",
                        ctaAction: {
                            navigation.analysisPath.append(AnalysisDestination.runner)
                        }
                    )
                }
                .frame(maxWidth: .infinity)
                .padding()
            } else {
                ScrollView {
                    VStack(spacing: AuraSpacing.sm) {
                        ForEach(runs) { run in
                            Button {
                                navigation.analysisPath.append(AnalysisDestination.detail(run))
                            } label: {
                                RunRow(run: run)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, AuraSpacing.screenHorizontal)
                    .padding(.vertical, AuraSpacing.md)
                }
            }
        }
        .background(AuraPalette.background.ignoresSafeArea())
        .navigationTitle("AI analysis")
        .toolbar {
            if !runs.isEmpty {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        navigation.analysisPath.append(AnalysisDestination.runner)
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "sparkles")
                            Text("Run")
                        }
                        .font(AuraType.headline)
                        .foregroundStyle(AuraPalette.onPrimary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Capsule().fill(AuraPalette.primary))
                    }
                }
            }
        }
    }
}

private struct RunRow: View {
    let run: AnalysisRun

    var body: some View {
        HStack(alignment: .top, spacing: AuraSpacing.sm) {
            VStack(alignment: .leading, spacing: 4) {
                Text(run.headline)
                    .font(AuraType.headline)
                    .foregroundStyle(AuraPalette.onSurface)
                    .multilineTextAlignment(.leading)
                MonoText(timestamp, font: AuraType.monoFootnote, color: AuraPalette.onSurfaceVariant)
            }
            Spacer(minLength: 8)
            VStack(alignment: .trailing, spacing: 6) {
                GuidancePill(guidance: run.guidance, compact: true)
                Image(systemName: "chevron.right")
                    .font(.caption.bold())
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

    private var timestamp: String {
        let f = DateFormatter()
        f.dateFormat = "d MMM yyyy · HH:mm"
        return f.string(from: run.completedAt)
    }
}
