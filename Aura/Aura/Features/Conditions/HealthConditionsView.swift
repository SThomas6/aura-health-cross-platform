import SwiftUI

struct HealthConditionsView: View {
    @Environment(\.healthConditionStore) private var healthConditionStore
    @State private var editing: HealthCondition? = nil
    @State private var showEditor = false
    @State private var pendingDelete: HealthCondition? = nil

    private var conditions: [HealthCondition] { healthConditionStore.conditions }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AuraSpacing.sm) {
                helperCard
                if conditions.isEmpty {
                    EmptyChartState(
                        title: "No conditions",
                        message: "Add any pre-existing conditions so the AI can factor them in.",
                        symbol: "cross.case",
                        ctaTitle: "Add condition",
                        ctaAction: openNewEditor
                    )
                    .padding(.top, AuraSpacing.lg)
                } else {
                    ForEach(conditions) { c in
                        ConditionRow(
                            condition: c,
                            onEdit: { editing = c; showEditor = true },
                            onDelete: { pendingDelete = c }
                        )
                    }
                }
            }
            .padding(.horizontal, AuraSpacing.screenHorizontal)
            .padding(.vertical, AuraSpacing.md)
        }
        .background(AuraPalette.background.ignoresSafeArea())
        .navigationTitle("Health conditions")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(action: openNewEditor) { Image(systemName: "plus") }
            }
        }
        .sheet(isPresented: $showEditor) {
            ConditionEditorSheet(editing: editing) { saved in
                healthConditionStore.upsert(saved)
                showEditor = false
                editing = nil
            }
            .presentationDetents([.medium])
        }
        .confirmationDialog(
            "Delete condition?",
            isPresented: Binding(
                get: { pendingDelete != nil },
                set: { if !$0 { pendingDelete = nil } }
            ),
            titleVisibility: .visible
        ) {
            Button("Delete", role: .destructive) {
                if let c = pendingDelete { healthConditionStore.delete(c.id) }
                pendingDelete = nil
            }
            Button("Cancel", role: .cancel) { pendingDelete = nil }
        } message: {
            Text("Symptoms linked to this condition will be unlinked but not deleted.")
        }
    }

    private func openNewEditor() {
        editing = nil
        showEditor = true
    }

    private var helperCard: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("What goes here?")
                .font(AuraType.headline)
            Text("List conditions you've been told you have — like asthma, diabetes, IBS. The AI uses these to give context to your patterns. They aren't shared anywhere outside Aura.")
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
}

private struct ConditionRow: View {
    let condition: HealthCondition
    let onEdit: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: AuraSpacing.sm) {
            VStack(alignment: .leading, spacing: 2) {
                Text(condition.name).font(AuraType.headline)
                if !condition.notes.isEmpty {
                    Text(condition.notes)
                        .font(AuraType.footnote)
                        .foregroundStyle(AuraPalette.onSurfaceVariant)
                }
            }
            Spacer()
            HStack(spacing: 0) {
                Button(action: onEdit) {
                    Image(systemName: "pencil")
                        .padding(8)
                }
                .buttonStyle(.plain)
                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .foregroundStyle(AuraPalette.error)
                        .padding(8)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(AuraSpacing.md)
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
