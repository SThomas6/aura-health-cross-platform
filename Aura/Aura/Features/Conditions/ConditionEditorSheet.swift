import SwiftUI

struct ConditionEditorSheet: View {
    let editing: HealthCondition?
    let onSave: (HealthCondition) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Condition") {
                    TextField("e.g. Mild asthma", text: $name)
                }
                Section("Notes (optional)") {
                    TextField("Diagnosed 2018, inhaler as needed.",
                              text: $notes, axis: .vertical)
                        .lineLimit(2...5)
                }
            }
            .navigationTitle(editing == nil ? "New condition" : "Edit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") { save() }.bold().disabled(name.isEmpty)
                }
            }
            .onAppear {
                if let c = editing {
                    name = c.name
                    notes = c.notes
                }
            }
        }
    }

    private func save() {
        let c = HealthCondition(
            id: editing?.id ?? UUID(),
            name: name,
            notes: notes,
            createdAt: editing?.createdAt ?? Date()
        )
        onSave(c)
    }
}
