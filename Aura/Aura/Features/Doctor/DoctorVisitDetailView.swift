import SwiftUI

struct DoctorVisitDetailView: View {
    let visit: DoctorVisit
    @Environment(\.navigation) private var navigation
    @Environment(\.dismiss) private var dismiss
    @Environment(\.doctorVisitStore) private var doctorVisitStore
    @Environment(\.symptomStore) private var symptomStore
    @State private var showDelete = false

    private var clearedLogs: [SymptomLog] {
        symptomStore.logs.filter { visit.coveredLogIds.contains($0.id) }
    }

    private var diagnosesWithLogs: [(DoctorDiagnosis, [SymptomLog])] {
        doctorVisitStore.diagnoses(for: visit.id).map { d in
            (d, symptomStore.logs.filter { d.linkedLogIds.contains($0.id) })
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AuraSpacing.section) {
                visitHeader

                Divider()

                ClearedLogsSection(logs: clearedLogs) { log in
                    navigation.openSymptom(log)
                }

                Divider()

                diagnosesSection
            }
            .padding(.horizontal, AuraSpacing.screenHorizontal)
            .padding(.top, AuraSpacing.md)
            .padding(.bottom, AuraSpacing.xxl)
        }
        .background(AuraPalette.background.ignoresSafeArea())
        .navigationTitle("Visit")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    navigation.doctorPath.append(DoctorDestination.editor(visit))
                } label: { Text("Edit") }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button(role: .destructive) {
                    showDelete = true
                } label: { Image(systemName: "trash") }
            }
        }
        .confirmationDialog("Delete this visit?",
                            isPresented: $showDelete,
                            titleVisibility: .visible) {
            Button("Delete", role: .destructive) { dismiss() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Linked symptoms will be un-cleared and their diagnosis tags will be removed.")
        }
    }

    private var visitHeader: some View {
        VStack(alignment: .leading, spacing: AuraSpacing.xs) {
            Text(visit.doctorName)
                .font(AuraType.title2)
                .foregroundStyle(AuraPalette.onBackground)
            MonoText(formattedDate, font: AuraType.monoFootnote, color: AuraPalette.onSurfaceVariant)
            if !visit.summary.isEmpty {
                Text(visit.summary)
                    .font(AuraType.body)
                    .foregroundStyle(AuraPalette.onSurface)
                    .padding(.top, AuraSpacing.xs)
            }
        }
    }

    private var diagnosesSection: some View {
        VStack(alignment: .leading, spacing: AuraSpacing.sm) {
            Text("Issues raised")
                .font(AuraType.title3)
                .foregroundStyle(AuraPalette.onBackground)
            Text("The AI treats linked symptoms as already-explained context.")
                .font(AuraType.footnote)
                .foregroundStyle(AuraPalette.onSurfaceVariant)
            if diagnosesWithLogs.isEmpty {
                Text("No diagnoses recorded yet.")
                    .font(AuraType.subheadline)
                    .foregroundStyle(AuraPalette.onSurfaceVariant)
                    .padding(AuraSpacing.md)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: AuraRadius.md, style: .continuous)
                            .fill(AuraPalette.surfaceVariant.opacity(0.45))
                    )
            } else {
                VStack(spacing: AuraSpacing.sm) {
                    ForEach(diagnosesWithLogs, id: \.0.id) { d, logs in
                        DiagnosisCard(diagnosis: d, linkedLogs: logs) { log in
                            navigation.openSymptom(log)
                        }
                    }
                }
            }
        }
    }

    private var formattedDate: String {
        let f = DateFormatter(); f.dateFormat = "EEEE, d MMMM yyyy"
        return f.string(from: visit.visitDate)
    }
}
