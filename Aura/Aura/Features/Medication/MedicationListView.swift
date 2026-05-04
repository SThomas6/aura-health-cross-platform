import SwiftUI

struct MedicationListView: View {
    @Environment(\.medicationStore) private var medicationStore
    @State private var globallyEnabled = true
    @State private var pendingDelete: MedicationReminder? = nil

    private var meds: [MedicationReminder] { medicationStore.reminders }

    /// Mock 30-day dose history.
    private var history: [DoseEvent] {
        let now = Date()
        let med = meds.first?.id ?? UUID()
        return [
            DoseEvent(id: UUID(), medicationId: med,
                      scheduledAt: Calendar.current.date(byAdding: .hour, value: -2, to: now)!,
                      status: .pending, actedAt: now),
            DoseEvent(id: UUID(), medicationId: med,
                      scheduledAt: Calendar.current.date(byAdding: .hour, value: -8, to: now)!,
                      status: .taken,
                      actedAt: Calendar.current.date(byAdding: .hour, value: -8, to: now)!),
            DoseEvent(id: UUID(), medicationId: med,
                      scheduledAt: Calendar.current.date(byAdding: .day, value: -1, to: now)!,
                      status: .snoozed,
                      actedAt: Calendar.current.date(byAdding: .day, value: -1, to: now)!),
            DoseEvent(id: UUID(), medicationId: med,
                      scheduledAt: Calendar.current.date(byAdding: .day, value: -2, to: now)!,
                      status: .missed,
                      actedAt: Calendar.current.date(byAdding: .day, value: -2, to: now)!)
        ]
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AuraSpacing.section) {
                if !globallyEnabled {
                    GlobalDisabledBanner(onEnable: { globallyEnabled = true })
                }
                if meds.isEmpty {
                    EmptyChartState(
                        title: "No reminders yet",
                        message: "Add a medication to schedule reminders.",
                        symbol: "pills"
                    )
                    .padding(.top, AuraSpacing.xxl)
                } else {
                    section(title: "Upcoming") {
                        VStack(spacing: AuraSpacing.sm) {
                            ForEach(meds) { m in
                                NavigationLink {
                                    MedicationEditorView(editing: m)
                                } label: {
                                    ReminderCard(
                                        reminder: m,
                                        onToggle: { newValue in
                                            medicationStore.setEnabled(m.id, newValue)
                                        },
                                        onEdit: {},
                                        onDelete: { pendingDelete = m }
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    section(title: "History (30 days)") {
                        VStack(spacing: AuraSpacing.xs) {
                            ForEach(history) { event in
                                HistoryEventRow(
                                    medicationName: meds.first(where: { $0.id == event.medicationId })?.name ?? "Medication",
                                    event: event,
                                    onSnooze: {},
                                    onTaken: {}
                                )
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, AuraSpacing.screenHorizontal)
            .padding(.vertical, AuraSpacing.md)
        }
        .background(AuraPalette.background.ignoresSafeArea())
        .navigationTitle("Medications")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink {
                    MedicationEditorView(editing: nil)
                } label: { Image(systemName: "plus") }
            }
        }
        .confirmationDialog(
            "Delete this reminder?",
            isPresented: Binding(
                get: { pendingDelete != nil },
                set: { if !$0 { pendingDelete = nil } }
            ),
            titleVisibility: .visible
        ) {
            Button("Delete", role: .destructive) {
                if let m = pendingDelete { medicationStore.delete(m.id) }
                pendingDelete = nil
            }
            Button("Cancel", role: .cancel) { pendingDelete = nil }
        }
    }

    @ViewBuilder
    private func section<Content: View>(title: String, @ViewBuilder _ content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: AuraSpacing.sm) {
            Text(title)
                .font(AuraType.title3)
                .foregroundStyle(AuraPalette.onBackground)
            content()
        }
    }
}

private struct GlobalDisabledBanner: View {
    let onEnable: () -> Void
    var body: some View {
        HStack {
            Image(systemName: "bell.slash.fill")
                .foregroundStyle(AuraPalette.error)
            VStack(alignment: .leading, spacing: 2) {
                Text("Reminders paused")
                    .font(AuraType.headline)
                Text("No medication reminders will fire until you re-enable them.")
                    .font(AuraType.footnote)
                    .foregroundStyle(AuraPalette.onErrorContainer)
            }
            Spacer()
            Button("Enable", action: onEnable)
                .font(AuraType.footnote)
                .foregroundStyle(AuraPalette.primary)
        }
        .padding(AuraSpacing.md)
        .background(
            RoundedRectangle(cornerRadius: AuraRadius.md, style: .continuous)
                .fill(AuraPalette.errorContainer.opacity(0.4))
        )
    }
}
