import SwiftUI

struct AnalysisDetailView: View {
    let run: AnalysisRun
    @Environment(\.dismiss) private var dismiss
    @Environment(\.navigation) private var navigation
    @Environment(\.analysisStore) private var analysisStore
    @State private var showDelete = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AuraSpacing.section) {
                GuidanceHero(run: run)

                VStack(alignment: .leading, spacing: AuraSpacing.sm) {
                    Text("Correlations & contributing factors")
                        .font(AuraType.title3)
                    MarkdownContentView(markdown: run.summaryMarkdown)
                }

                NhsReferenceCard()

                HealthDataConsideredCard(metrics: run.includedHealthMetrics)

                MonoText("\(run.includedLogIds.count) symptom log\(run.includedLogIds.count == 1 ? "" : "s") analysed",
                         font: AuraType.monoFootnote,
                         color: AuraPalette.onSurfaceVariant)
                    .frame(maxWidth: .infinity, alignment: .center)

                Button {
                    // pushed when Reports rebuild handles deep-link
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "doc.text")
                        Text("Generate health report")
                    }
                    .font(AuraType.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                }
                .buttonStyle(.borderedProminent)
                .tint(AuraPalette.primary)
            }
            .padding(.horizontal, AuraSpacing.screenHorizontal)
            .padding(.vertical, AuraSpacing.md)
        }
        .background(AuraPalette.background.ignoresSafeArea())
        .navigationTitle("Analysis")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(role: .destructive) {
                    showDelete = true
                } label: { Image(systemName: "trash") }
            }
        }
        .confirmationDialog("Delete this analysis?",
                            isPresented: $showDelete,
                            titleVisibility: .visible) {
            Button("Delete", role: .destructive) {
                analysisStore.delete(run.id)
                dismiss()
            }
            Button("Cancel", role: .cancel) {}
        }
    }
}
