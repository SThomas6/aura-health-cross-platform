import SwiftUI

struct LogSymptomView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.symptomStore) private var symptomStore

    @State private var symptomName: String = ""
    @State private var customSymptom: String = ""
    @State private var description: String = ""
    @State private var startDate: Date = Date()
    @State private var hasEndDate: Bool = false
    @State private var endDate: Date = Date()
    @State private var severity: Double = 5
    @State private var medication: String = ""
    @State private var selectedTags: Set<String> = []
    @State private var notes: String = ""
    @State private var includeLocation: Bool = true
    @State private var photoIds: [UUID] = []
    @State private var validationErrors: [String] = []

    @State private var showStartDatePicker = false
    @State private var showStartTimePicker = false
    @State private var showEndDatePicker = false
    @State private var showEndTimePicker = false

    var editing: SymptomLog? = nil

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AuraSpacing.section) {
                if !validationErrors.isEmpty {
                    ErrorBanner(errors: validationErrors)
                }

                symptomSection
                whenSection
                SeveritySliderHero(severity: $severity)
                contextSection
                medicationSection
                notesSection
                LocationOptInCard(
                    includeLocation: $includeLocation,
                    capturedPlaceName: includeLocation ? "London, UK" : nil
                )
                PhotoAttachmentsEditor(photoIds: $photoIds)

                Button { save() } label: {
                    Text(editing == nil ? "Save symptom" : "Save changes")
                        .font(AuraType.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .buttonStyle(.borderedProminent)
                .tint(AuraPalette.primary)
                .disabled(symptomName.isEmpty && customSymptom.isEmpty)
            }
            .padding(.horizontal, AuraSpacing.screenHorizontal)
            .padding(.vertical, AuraSpacing.md)
        }
        .background(AuraPalette.background.ignoresSafeArea())
        .navigationTitle(editing == nil ? "Log a symptom" : "Edit log")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button("Cancel") { dismiss() }
            }
        }
        .sheet(isPresented: $showStartDatePicker) {
            graphicalDateSheet(selection: $startDate) { showStartDatePicker = false }
        }
        .sheet(isPresented: $showStartTimePicker) {
            wheelTimeSheet(selection: $startDate) { showStartTimePicker = false }
        }
        .sheet(isPresented: $showEndDatePicker) {
            graphicalDateSheet(selection: $endDate) { showEndDatePicker = false }
        }
        .sheet(isPresented: $showEndTimePicker) {
            wheelTimeSheet(selection: $endDate) { showEndTimePicker = false }
        }
        .onAppear { load() }
    }

    // MARK: - Sections

    private var symptomSection: some View {
        VStack(alignment: .leading, spacing: AuraSpacing.sm) {
            Text("Symptom")
                .font(AuraType.title3)
            Menu {
                ForEach(Catalog.presetSymptoms, id: \.self) { name in
                    Button(name) { symptomName = name }
                }
            } label: {
                HStack {
                    Text(symptomName.isEmpty ? "Select…" : symptomName)
                        .foregroundStyle(symptomName.isEmpty
                                         ? AuraPalette.onSurfaceVariant
                                         : AuraPalette.onSurface)
                    Spacer()
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.caption.bold())
                        .foregroundStyle(AuraPalette.onSurfaceVariant)
                }
                .padding(AuraSpacing.md)
                .background(fieldBg)
            }
            if symptomName == "Other" {
                TextField("Describe", text: $customSymptom)
                    .padding(AuraSpacing.md)
                    .background(fieldBg)
            }
            TextField("Description (optional)", text: $description, axis: .vertical)
                .lineLimit(2...4)
                .padding(AuraSpacing.md)
                .background(fieldBg)
        }
    }

    private var whenSection: some View {
        VStack(alignment: .leading, spacing: AuraSpacing.sm) {
            Text("When did it start?")
                .font(AuraType.title3)
            HStack {
                PillButton(symbol: "calendar", title: dateText(startDate), style: .tonal) {
                    showStartDatePicker = true
                }
                PillButton(symbol: "clock", title: timeText(startDate), style: .tonal) {
                    showStartTimePicker = true
                }
                Spacer()
            }
            Toggle(isOn: $hasEndDate) {
                Text("Symptom has ended")
                    .font(AuraType.subheadline)
            }
            .tint(AuraPalette.primary)
            if hasEndDate {
                HStack {
                    PillButton(symbol: "calendar", title: dateText(endDate), style: .tonal) {
                        showEndDatePicker = true
                    }
                    PillButton(symbol: "clock", title: timeText(endDate), style: .tonal) {
                        showEndTimePicker = true
                    }
                    Spacer()
                }
            }
        }
    }

    private var contextSection: some View {
        VStack(alignment: .leading, spacing: AuraSpacing.sm) {
            Text("Context")
                .font(AuraType.title3)
            FlowLayout(spacing: 6) {
                ForEach(Catalog.contextTags, id: \.self) { tag in
                    Button {
                        if selectedTags.contains(tag) { selectedTags.remove(tag) }
                        else { selectedTags.insert(tag) }
                    } label: {
                        TagChip(text: tag, isSelected: selectedTags.contains(tag))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var medicationSection: some View {
        VStack(alignment: .leading, spacing: AuraSpacing.sm) {
            Text("Medication taken")
                .font(AuraType.title3)
            TextField("e.g. Ibuprofen 400mg, or leave blank", text: $medication)
                .padding(AuraSpacing.md)
                .background(fieldBg)
        }
    }

    private var notesSection: some View {
        VStack(alignment: .leading, spacing: AuraSpacing.sm) {
            Text("Notes")
                .font(AuraType.title3)
            TextField("Anything else worth remembering?", text: $notes, axis: .vertical)
                .lineLimit(3...6)
                .padding(AuraSpacing.md)
                .background(fieldBg)
        }
    }

    // MARK: - Helpers

    private var fieldBg: some View {
        RoundedRectangle(cornerRadius: AuraRadius.md, style: .continuous)
            .fill(AuraPalette.surfaceVariant.opacity(0.45))
    }

    private func dateText(_ d: Date) -> String {
        let f = DateFormatter(); f.dateFormat = "d MMM yyyy"
        return f.string(from: d)
    }
    private func timeText(_ d: Date) -> String {
        let f = DateFormatter(); f.dateFormat = "HH:mm"
        return f.string(from: d)
    }

    @ViewBuilder
    private func graphicalDateSheet(selection: Binding<Date>, onDone: @escaping () -> Void) -> some View {
        NavigationStack {
            DatePicker("Date", selection: selection, displayedComponents: .date)
                .datePickerStyle(.graphical)
                .labelsHidden()
                .padding()
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Done", action: onDone).bold()
                    }
                }
        }
        .presentationDetents([.medium])
    }

    @ViewBuilder
    private func wheelTimeSheet(selection: Binding<Date>, onDone: @escaping () -> Void) -> some View {
        NavigationStack {
            DatePicker("Time", selection: selection, displayedComponents: .hourAndMinute)
                .datePickerStyle(.wheel)
                .labelsHidden()
                .padding()
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Done", action: onDone).bold()
                    }
                }
        }
        .presentationDetents([.medium])
    }

    private func load() {
        guard let log = editing else { return }
        symptomName = Catalog.presetSymptoms.contains(log.symptomName)
            ? log.symptomName
            : "Other"
        if symptomName == "Other" { customSymptom = log.symptomName }
        description = log.description
        startDate = log.startAt
        if let end = log.endAt {
            hasEndDate = true
            endDate = end
        }
        severity = Double(log.severity)
        medication = log.medication
        selectedTags = Set(log.contextTags)
        notes = log.notes
        photoIds = log.photoIds
    }

    private func save() {
        var errs: [String] = []
        let resolved = symptomName == "Other"
            ? customSymptom.trimmingCharacters(in: .whitespaces)
            : symptomName
        if resolved.isEmpty { errs.append("Pick a symptom.") }
        if hasEndDate && endDate < startDate {
            errs.append("End time must be after start time.")
        }
        validationErrors = errs
        guard errs.isEmpty else { return }

        let log = SymptomLog(
            id: editing?.id ?? UUID(),
            symptomName: resolved,
            description: description,
            startAt: startDate,
            endAt: hasEndDate ? endDate : nil,
            severity: Int(severity),
            medication: medication,
            contextTags: Array(selectedTags),
            notes: notes,
            createdAt: editing?.createdAt ?? Date(),
            locationName: includeLocation ? "London, UK" : nil,
            weatherDescription: includeLocation ? "Clear" : nil,
            temperatureCelsius: includeLocation ? 12.0 : nil,
            humidityPercent: includeLocation ? 65 : nil,
            pressureHpa: includeLocation ? 1018.0 : nil,
            airQualityIndex: includeLocation ? 31 : nil,
            photoIds: photoIds,
            diagnosisId: editing?.diagnosisId
        )
        symptomStore.upsert(log)
        dismiss()
    }
}
