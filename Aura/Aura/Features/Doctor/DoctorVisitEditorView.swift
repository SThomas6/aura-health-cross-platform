import SwiftUI

struct DoctorVisitEditorView: View {
    let editing: DoctorVisit?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.doctorVisitStore) private var doctorVisitStore

    @State private var doctorName: String = ""
    @State private var visitDate: Date = Date()
    @State private var summary: String = ""
    @State private var coveredLogIds: Set<UUID> = []
    @State private var diagnoses: [DraftDiagnosis] = []

    @State private var showDatePicker = false
    @State private var showCoveredPicker = false
    @State private var diagnosisLogPickerFor: UUID? = nil
    @State private var showDeleteConfirm = false
    @State private var validationErrors: [String] = []

    /// Set of all log IDs already attached to either bucket — passed to
    /// LogPickerSheet to enforce single-bucket constraint.
    private var allUsedLogIds: Set<UUID> {
        var s = coveredLogIds
        for d in diagnoses { s.formUnion(d.linkedLogIds) }
        return s
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AuraSpacing.section) {
                if !validationErrors.isEmpty {
                    ErrorBanner(errors: validationErrors)
                }

                section(title: "Visit details") {
                    TextField("Doctor's name", text: $doctorName)
                        .padding(AuraSpacing.md)
                        .background(fieldBg)

                    HStack {
                        Text("Visit date")
                            .foregroundStyle(AuraPalette.onSurfaceVariant)
                        Spacer()
                        PillButton(
                            symbol: "calendar",
                            title: format(visitDate),
                            style: .tonal
                        ) { showDatePicker = true }
                    }
                    .padding(AuraSpacing.md)
                    .background(fieldBg)
                }

                section(title: "Summary") {
                    TextField("Reviewed headaches; no cause for concern.",
                              text: $summary, axis: .vertical)
                        .lineLimit(3...8)
                        .padding(AuraSpacing.md)
                        .background(fieldBg)
                }

                Divider()

                clearedSection
                Divider()
                diagnosesSection

                Button { save() } label: {
                    Text(editing == nil ? "Save visit" : "Save changes")
                        .font(AuraType.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .buttonStyle(.borderedProminent)
                .tint(AuraPalette.primary)

                if editing != nil {
                    Button(role: .destructive) {
                        showDeleteConfirm = true
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "trash")
                            Text("Delete visit")
                        }
                        .font(AuraType.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                    }
                    .buttonStyle(.bordered)
                    .tint(AuraPalette.error)
                }
            }
            .padding(.horizontal, AuraSpacing.screenHorizontal)
            .padding(.vertical, AuraSpacing.md)
        }
        .background(AuraPalette.background.ignoresSafeArea())
        .navigationTitle(editing == nil ? "New visit" : "Edit visit")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { load() }
        .sheet(isPresented: $showDatePicker) {
            NavigationStack {
                DatePicker("Visit date", selection: $visitDate, displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .padding()
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button("Done") { showDatePicker = false }.bold()
                        }
                    }
            }
            .presentationDetents([.medium])
        }
        .sheet(isPresented: $showCoveredPicker) {
            LogPickerSheet(
                allLogs: MockData.symptomLogs,
                alreadyUsedIds: allUsedLogIds.subtracting(coveredLogIds),
                selected: $coveredLogIds,
                title: "Cleared symptoms"
            )
        }
        .sheet(isPresented: Binding(
            get: { diagnosisLogPickerFor != nil },
            set: { if !$0 { diagnosisLogPickerFor = nil } }
        )) {
            if let id = diagnosisLogPickerFor,
               let idx = diagnoses.firstIndex(where: { $0.id == id }) {
                LogPickerSheet(
                    allLogs: MockData.symptomLogs,
                    alreadyUsedIds: allUsedLogIds.subtracting(diagnoses[idx].linkedLogIds),
                    selected: $diagnoses[idx].linkedLogIds,
                    title: "Linked symptoms"
                )
            }
        }
        .confirmationDialog("Delete this visit?",
                            isPresented: $showDeleteConfirm,
                            titleVisibility: .visible) {
            Button("Delete", role: .destructive) { dismiss() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Linked symptoms will be un-cleared and their diagnosis tags will be removed.")
        }
    }

    // MARK: - Cleared symptoms section

    private var clearedSection: some View {
        VStack(alignment: .leading, spacing: AuraSpacing.sm) {
            HStack {
                Text("Symptoms the doctor cleared")
                    .font(AuraType.title3)
                Spacer()
                PillButton(symbol: "checklist", title: "Pick", style: .outlined) {
                    showCoveredPicker = true
                }
            }
            if coveredLogIds.isEmpty {
                Text("None selected.")
                    .font(AuraType.footnote)
                    .foregroundStyle(AuraPalette.onSurfaceVariant)
            } else {
                FlowLayout(spacing: 6) {
                    ForEach(MockData.symptomLogs.filter { coveredLogIds.contains($0.id) }) { log in
                        TagChip(text: log.symptomName, isSelected: true)
                    }
                }
            }
        }
    }

    // MARK: - Diagnoses

    private var diagnosesSection: some View {
        VStack(alignment: .leading, spacing: AuraSpacing.sm) {
            HStack {
                Text("Diagnoses given at this visit")
                    .font(AuraType.title3)
                Spacer()
                Button {
                    diagnoses.append(DraftDiagnosis())
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "plus")
                        Text("Add")
                    }
                    .font(AuraType.footnote)
                    .foregroundStyle(AuraPalette.primary)
                }
            }
            ForEach($diagnoses) { $d in
                DraftDiagnosisEditor(
                    diagnosis: $d,
                    onPickLogs: { diagnosisLogPickerFor = d.id },
                    onRemove: { diagnoses.removeAll { $0.id == d.id } }
                )
            }
        }
    }

    // MARK: - Helpers

    private var fieldBg: some View {
        RoundedRectangle(cornerRadius: AuraRadius.md, style: .continuous)
            .fill(AuraPalette.surfaceVariant.opacity(0.45))
    }

    @ViewBuilder
    private func section<Content: View>(title: String, @ViewBuilder _ body: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: AuraSpacing.sm) {
            Text(title)
                .font(AuraType.title3)
                .foregroundStyle(AuraPalette.onBackground)
            body()
        }
    }

    private func format(_ d: Date) -> String {
        let f = DateFormatter(); f.dateFormat = "d MMM yyyy"
        return f.string(from: d)
    }

    private func load() {
        guard let v = editing else { return }
        doctorName = v.doctorName
        visitDate = v.visitDate
        summary = v.summary
        coveredLogIds = v.coveredLogIds
        diagnoses = doctorVisitStore.diagnoses(for: v.id).map { DraftDiagnosis($0) }
    }

    private func save() {
        var errs: [String] = []
        if doctorName.trimmingCharacters(in: .whitespaces).isEmpty {
            errs.append("Add the doctor's name.")
        }
        for (i, d) in diagnoses.enumerated() where d.label.trimmingCharacters(in: .whitespaces).isEmpty {
            errs.append("Diagnosis \(i + 1) needs a label.")
        }
        validationErrors = errs
        guard errs.isEmpty else { return }

        let visit = DoctorVisit(
            id: editing?.id ?? UUID(),
            doctorName: doctorName,
            visitDate: visitDate,
            summary: summary,
            coveredLogIds: coveredLogIds,
            diagnosisIds: diagnoses.map(\.id),
            createdAt: editing?.createdAt ?? Date()
        )
        let diagnosisDomains = diagnoses.map { d in
            DoctorDiagnosis(
                id: d.id,
                visitId: visit.id,
                label: d.label,
                notes: d.notes,
                linkedLogIds: d.linkedLogIds
            )
        }
        doctorVisitStore.upsert(visit, diagnoses: diagnosisDomains)
        dismiss()
    }
}

/// Mutable diagnosis for the editor. Mirrors `DoctorDiagnosis` plus a draft id.
struct DraftDiagnosis: Identifiable {
    let id: UUID
    var label: String
    var notes: String
    var linkedLogIds: Set<UUID>

    init() {
        id = UUID()
        label = ""
        notes = ""
        linkedLogIds = []
    }
    init(_ d: DoctorDiagnosis) {
        id = d.id
        label = d.label
        notes = d.notes
        linkedLogIds = d.linkedLogIds
    }
}

private struct DraftDiagnosisEditor: View {
    @Binding var diagnosis: DraftDiagnosis
    let onPickLogs: () -> Void
    let onRemove: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: AuraSpacing.sm) {
            HStack {
                Text("Diagnosis")
                    .font(AuraType.headline)
                Spacer()
                Button(action: onRemove) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(AuraPalette.onSurfaceVariant)
                }
                .buttonStyle(.plain)
            }
            TextField("Label (e.g. Migraine)", text: $diagnosis.label)
                .padding(AuraSpacing.md)
                .background(
                    RoundedRectangle(cornerRadius: AuraRadius.md, style: .continuous)
                        .fill(AuraPalette.surface)
                )
            TextField("Notes — these stay private and are NOT sent to the AI.",
                      text: $diagnosis.notes, axis: .vertical)
                .lineLimit(2...4)
                .padding(AuraSpacing.md)
                .background(
                    RoundedRectangle(cornerRadius: AuraRadius.md, style: .continuous)
                        .fill(AuraPalette.surface)
                )
            HStack {
                Text("\(diagnosis.linkedLogIds.count) linked symptom\(diagnosis.linkedLogIds.count == 1 ? "" : "s")")
                    .font(AuraType.footnote)
                    .foregroundStyle(AuraPalette.onSurfaceVariant)
                Spacer()
                PillButton(symbol: "link", title: "Link symptoms", style: .outlined, action: onPickLogs)
            }
        }
        .padding(AuraSpacing.md)
        .background(
            RoundedRectangle(cornerRadius: AuraRadius.lg, style: .continuous)
                .fill(AuraPalette.surfaceVariant.opacity(0.45))
        )
    }
}
