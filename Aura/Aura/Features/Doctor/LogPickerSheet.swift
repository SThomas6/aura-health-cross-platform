import SwiftUI

/// Modal sheet that presents a checklist of symptom logs to attach to a
/// doctor visit (cleared bucket) or a diagnosis (linked bucket). Logs
/// already in another bucket are shown disabled with a hint.
struct LogPickerSheet: View {
    let allLogs: [SymptomLog]
    let alreadyUsedIds: Set<UUID>      // IDs blocked by another bucket
    @Binding var selected: Set<UUID>
    let title: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                ForEach(allLogs) { log in
                    let blocked = alreadyUsedIds.contains(log.id) && !selected.contains(log.id)
                    Button {
                        guard !blocked else { return }
                        if selected.contains(log.id) { selected.remove(log.id) }
                        else { selected.insert(log.id) }
                    } label: {
                        HStack(spacing: AuraSpacing.sm) {
                            Image(systemName: selected.contains(log.id)
                                  ? "checkmark.circle.fill"
                                  : "circle")
                                .foregroundStyle(selected.contains(log.id)
                                                 ? AuraPalette.primary
                                                 : AuraPalette.onSurfaceVariant)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(log.symptomName)
                                    .font(AuraType.headline)
                                    .foregroundStyle(blocked
                                                     ? AuraPalette.onSurfaceVariant
                                                     : AuraPalette.onSurface)
                                MonoText(shortDate(log.startAt),
                                         font: AuraType.monoFootnote,
                                         color: AuraPalette.onSurfaceVariant)
                                if blocked {
                                    Text("Already used in another bucket")
                                        .font(AuraType.caption)
                                        .foregroundStyle(AuraPalette.error)
                                }
                            }
                            Spacer()
                            SeverityPill(severity: log.severity, compact: true)
                        }
                    }
                    .buttonStyle(.plain)
                    .disabled(blocked)
                }
            }
            .listStyle(.plain)
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }.bold()
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private func shortDate(_ d: Date) -> String {
        let f = DateFormatter(); f.dateFormat = "d MMM yyyy"
        return f.string(from: d)
    }
}
