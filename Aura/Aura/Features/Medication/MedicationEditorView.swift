import SwiftUI

struct MedicationEditorView: View {
    let editing: MedicationReminder?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.medicationStore) private var medicationStore

    @State private var name = ""
    @State private var dosage = ""
    @State private var freqKind: FreqKind = .daily
    @State private var weeklyDays: Set<Int> = []
    @State private var oneOffDate: Date = Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date()
    @State private var time = Date()
    @State private var enabled = true
    @State private var showTimePicker = false
    @State private var showOneOffDatePicker = false
    @State private var showDeleteConfirm = false
    @State private var validationErrors: [String] = []

    enum FreqKind: String, CaseIterable, Identifiable {
        case daily = "Daily"
        case weekly = "Weekly"
        case oneOff = "One-off"
        var id: String { rawValue }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AuraSpacing.section) {
                if !validationErrors.isEmpty {
                    ErrorBanner(errors: validationErrors)
                }

                section(title: "Medication") {
                    TextField("Name (e.g. Ibuprofen)", text: $name)
                        .padding(AuraSpacing.md)
                        .background(fieldBg)
                    TextField("Dosage (e.g. 200mg, 1 tablet)", text: $dosage)
                        .padding(AuraSpacing.md)
                        .background(fieldBg)
                }

                section(title: "Time of day") {
                    HStack {
                        PillButton(symbol: "clock",
                                   title: timeText,
                                   style: .tonal) { showTimePicker = true }
                        Spacer()
                    }
                }

                section(title: "Frequency") {
                    Picker("Frequency", selection: $freqKind) {
                        ForEach(FreqKind.allCases) { Text($0.rawValue).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    Group {
                        switch freqKind {
                        case .daily:
                            Text("Fires every day at the selected time.")
                        case .weekly:
                            VStack(alignment: .leading, spacing: AuraSpacing.sm) {
                                WeekdayChips(selected: $weeklyDays)
                                if weeklyDays.isEmpty {
                                    Text("Pick at least one day.")
                                        .font(AuraType.caption)
                                        .foregroundStyle(AuraPalette.error)
                                }
                            }
                        case .oneOff:
                            HStack {
                                PillButton(symbol: "calendar",
                                           title: oneOffDateText,
                                           style: .tonal) { showOneOffDatePicker = true }
                                Spacer()
                            }
                        }
                    }
                    .font(AuraType.footnote)
                    .foregroundStyle(AuraPalette.onSurfaceVariant)
                }

                section(title: "Reminder enabled") {
                    Toggle(isOn: $enabled) {
                        Text("Pausing keeps the schedule without firing.")
                            .font(AuraType.footnote)
                            .foregroundStyle(AuraPalette.onSurfaceVariant)
                    }
                    .tint(AuraPalette.primary)
                    .padding(AuraSpacing.md)
                    .background(fieldBg)
                }

                Button { save() } label: {
                    Text(editing == nil ? "Save reminder" : "Save changes")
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
                            Text("Delete reminder")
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
        .navigationTitle(editing == nil ? "New reminder" : "Edit reminder")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { load() }
        .sheet(isPresented: $showTimePicker) {
            NavigationStack {
                DatePicker("Time", selection: $time, displayedComponents: .hourAndMinute)
                    .datePickerStyle(.wheel)
                    .labelsHidden()
                    .padding()
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button("Done") { showTimePicker = false }.bold()
                        }
                    }
            }
            .presentationDetents([.medium])
        }
        .sheet(isPresented: $showOneOffDatePicker) {
            NavigationStack {
                DatePicker("Date", selection: $oneOffDate, in: Date()..., displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .padding()
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button("Done") { showOneOffDatePicker = false }.bold()
                        }
                    }
            }
            .presentationDetents([.medium])
        }
        .confirmationDialog("Delete this reminder?",
                            isPresented: $showDeleteConfirm,
                            titleVisibility: .visible) {
            Button("Delete", role: .destructive) { dismiss() }
            Button("Cancel", role: .cancel) {}
        }
    }

    private var fieldBg: some View {
        RoundedRectangle(cornerRadius: AuraRadius.md, style: .continuous)
            .fill(AuraPalette.surfaceVariant.opacity(0.45))
    }

    @ViewBuilder
    private func section<Content: View>(title: String, @ViewBuilder _ content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: AuraSpacing.sm) {
            Text(title).font(AuraType.title3)
            content()
        }
    }

    private var timeText: String {
        let f = DateFormatter(); f.dateFormat = "HH:mm"
        return f.string(from: time)
    }
    private var oneOffDateText: String {
        let f = DateFormatter(); f.dateFormat = "d MMM yyyy"
        return f.string(from: oneOffDate)
    }

    private func load() {
        guard let m = editing else { return }
        name = m.name
        dosage = m.dosage
        enabled = m.enabled
        let cal = Calendar.current
        time = cal.date(bySettingHour: m.timeOfDayMinutes / 60,
                        minute: m.timeOfDayMinutes % 60,
                        second: 0, of: Date()) ?? Date()
        switch m.frequency {
        case .daily: freqKind = .daily
        case .weekly(let days): freqKind = .weekly; weeklyDays = days
        case .oneOff(let date): freqKind = .oneOff; oneOffDate = date
        }
    }

    private func save() {
        var errs: [String] = []
        if name.trimmingCharacters(in: .whitespaces).isEmpty {
            errs.append("Add a medication name.")
        }
        if freqKind == .weekly && weeklyDays.isEmpty {
            errs.append("Pick at least one weekday.")
        }
        validationErrors = errs
        guard errs.isEmpty else { return }

        let cal = Calendar.current
        let comps = cal.dateComponents([.hour, .minute], from: time)
        let timeOfDayMinutes = (comps.hour ?? 0) * 60 + (comps.minute ?? 0)
        let frequency: MedicationFrequency
        switch freqKind {
        case .daily:  frequency = .daily
        case .weekly: frequency = .weekly(daysOfWeek: weeklyDays)
        case .oneOff: frequency = .oneOff(at: oneOffDate)
        }

        let med = MedicationReminder(
            id: editing?.id ?? UUID(),
            name: name,
            dosage: dosage,
            frequency: frequency,
            timeOfDayMinutes: timeOfDayMinutes,
            enabled: enabled,
            createdAt: editing?.createdAt ?? Date()
        )
        medicationStore.upsert(med)
        dismiss()
    }
}
