import SwiftUI

struct AnalysisRunnerView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.analysisStore) private var analysisStore
    @Environment(\.symptomStore) private var symptomStore

    @State private var displayName: String = MockData.userProfile.displayName
    @State private var dob: Date? = MockData.userProfile.dateOfBirth
    @State private var userContext: String = ""
    @State private var isRunning: Bool = false
    @State private var result: AnalysisRun?

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: AuraSpacing.section) {
                    IntroCard()
                    ProfileCard(displayName: $displayName, dateOfBirth: $dob)
                    contextCard
                    triggerButton
                    if isRunning {
                        runningPlaceholder
                    } else if let result {
                        resultCard(result)
                            .id("result")
                    }
                }
                .padding(.horizontal, AuraSpacing.screenHorizontal)
                .padding(.vertical, AuraSpacing.md)
            }
            .onChange(of: result?.id) { _, _ in
                if result != nil {
                    withAnimation { proxy.scrollTo("result", anchor: .top) }
                }
            }
        }
        .background(AuraPalette.background.ignoresSafeArea())
        .navigationTitle("New analysis")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var contextCard: some View {
        VStack(alignment: .leading, spacing: AuraSpacing.sm) {
            Text("Additional context (optional)")
                .font(AuraType.title3)
            Text("What should the AI know? Recent stress, travel, new medication?")
                .font(AuraType.footnote)
                .foregroundStyle(AuraPalette.onSurfaceVariant)
            TextField("e.g. Started a new role this week, sleeping less than usual.",
                      text: $userContext, axis: .vertical)
                .lineLimit(3...6)
                .padding(AuraSpacing.md)
                .background(
                    RoundedRectangle(cornerRadius: AuraRadius.md, style: .continuous)
                        .fill(AuraPalette.surfaceVariant.opacity(0.45))
                )
        }
    }

    private var triggerButton: some View {
        Button { runAnalysis() } label: {
            HStack(spacing: 8) {
                if isRunning {
                    ProgressView().tint(.white)
                    Text("Analysing…")
                } else {
                    Image(systemName: "sparkles")
                    Text("Run AI analysis")
                }
            }
            .font(AuraType.headline)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
        }
        .buttonStyle(.borderedProminent)
        .tint(AuraPalette.primary)
        .disabled(isRunning)
    }

    private var runningPlaceholder: some View {
        VStack(spacing: 8) {
            ProgressView()
            Text("Aura is sifting through your last 14 days…")
                .font(AuraType.footnote)
                .foregroundStyle(AuraPalette.onSurfaceVariant)
        }
        .frame(maxWidth: .infinity)
        .padding(AuraSpacing.lg)
        .background(
            RoundedRectangle(cornerRadius: AuraRadius.lg, style: .continuous)
                .fill(AuraPalette.surface)
        )
    }

    private func resultCard(_ run: AnalysisRun) -> some View {
        VStack(alignment: .leading, spacing: AuraSpacing.sm) {
            HStack {
                Text("AI summary")
                    .font(AuraType.title3)
                Spacer()
                GuidancePill(guidance: run.guidance)
            }
            MarkdownContentView(markdown: run.summaryMarkdown)
            NhsReferenceCard()
            HStack {
                Spacer()
                Button("Done") { dismiss() }
                    .buttonStyle(.borderedProminent)
                    .tint(AuraPalette.primary)
            }
            .padding(.top, AuraSpacing.sm)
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

    private func runAnalysis() {
        isRunning = true
        result = nil
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            isRunning = false
            // Build a fresh run referencing the user's actual symptom logs.
            let logs = symptomStore.logs
            let run = AnalysisRun(
                id: UUID(),
                completedAt: Date(),
                guidance: logs.contains(where: { $0.severity >= 7 }) ? .attention : .allClear,
                headline: logs.contains(where: { $0.severity >= 7 })
                    ? "Higher-severity episodes worth discussing with your GP"
                    : "Your symptoms have been mild this week",
                summaryMarkdown: """
                ## Summary

                Across **\(logs.count) episode\(logs.count == 1 ? "" : "s")** logged recently, Aura found:

                - Severity averaged **\(String(format: "%.1f", averageSeverity(logs)))** out of 10.
                - **\(topSymptom(logs))** appeared most often.
                - Stress and poor sleep show up alongside higher-severity entries.

                ## Suggested next steps

                1. Keep tracking sleep alongside your symptoms — patterns sharpen with two more weeks of data.
                2. If episodes worsen or change in character, contact your GP.

                *This is informational only and does not replace medical advice.*
                """,
                includedLogIds: logs.map(\.id),
                includedHealthMetrics: ["sleep", "heart_rate"]
            )
            analysisStore.add(run)
            result = run
        }
    }

    private func averageSeverity(_ logs: [SymptomLog]) -> Double {
        guard !logs.isEmpty else { return 0 }
        return Double(logs.reduce(0) { $0 + $1.severity }) / Double(logs.count)
    }

    private func topSymptom(_ logs: [SymptomLog]) -> String {
        let counts = Dictionary(grouping: logs, by: \.symptomName).mapValues(\.count)
        return counts.max(by: { $0.value < $1.value })?.key ?? "your most common symptom"
    }
}
