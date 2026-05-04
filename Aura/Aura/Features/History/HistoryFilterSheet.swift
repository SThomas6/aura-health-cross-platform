import SwiftUI

/// Modal filter sheet matching Android's `FilterSheet`. Bound to a
/// `HistoryFilterModel`. Apply button dismisses, Clear resets in-place.
struct HistoryFilterSheet: View {
    @Bindable var filter: HistoryFilterModel
    let availableTags: [String]
    @Environment(\.dismiss) private var dismiss

    @State private var showFromPicker = false
    @State private var showToPicker = false

    private var fromBinding: Binding<Date> {
        Binding(get: { filter.fromDate ?? Date() }, set: { filter.fromDate = $0 })
    }
    private var toBinding: Binding<Date> {
        Binding(get: { filter.toDate ?? Date() }, set: { filter.toDate = $0 })
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Search logs", text: $filter.query)
                        .textInputAutocapitalization(.never)
                } header: { Text("Search") }

                Section {
                    SeverityRangeRow(range: $filter.severityRange)
                } header: { Text("Severity") }

                Section {
                    HStack {
                        PillButton(
                            symbol: "calendar",
                            title: filter.fromDate.map { format($0) } ?? "From",
                            style: .tonal
                        ) { showFromPicker = true }
                        if filter.fromDate != nil {
                            Button {
                                filter.fromDate = nil
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(AuraPalette.onSurfaceVariant)
                            }
                            .buttonStyle(.plain)
                        }
                        Spacer()
                        PillButton(
                            symbol: "calendar",
                            title: filter.toDate.map { format($0) } ?? "To",
                            style: .tonal
                        ) { showToPicker = true }
                        if filter.toDate != nil {
                            Button {
                                filter.toDate = nil
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(AuraPalette.onSurfaceVariant)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                } header: { Text("Date range") }

                Section {
                    FlowLayout(spacing: 6) {
                        ForEach(availableTags, id: \.self) { tag in
                            Button {
                                if filter.selectedTags.contains(tag) {
                                    filter.selectedTags.remove(tag)
                                } else {
                                    filter.selectedTags.insert(tag)
                                }
                            } label: {
                                TagChip(text: tag, isSelected: filter.selectedTags.contains(tag))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 4)
                } header: { Text("Context tags") }

                Section {
                    Picker("Sort", selection: $filter.sort) {
                        ForEach(HistoryFilterModel.Sort.allCases) { s in
                            Text(s.rawValue).tag(s)
                        }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                } header: { Text("Sort") }

                Section {
                    Button {
                        dismiss()
                    } label: {
                        Text("Apply")
                            .bold()
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(AuraPalette.primary)
                }
            }
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Clear") { filter.clear() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
            .sheet(isPresented: $showFromPicker) {
                NavigationStack {
                    DatePicker("From", selection: fromBinding, displayedComponents: .date)
                        .datePickerStyle(.graphical)
                        .padding()
                        .navigationTitle("From")
                        .navigationBarTitleDisplayMode(.inline)
                        .toolbar {
                            ToolbarItem(placement: .topBarTrailing) {
                                Button("Done") { showFromPicker = false }.bold()
                            }
                        }
                }
                .presentationDetents([.medium])
            }
            .sheet(isPresented: $showToPicker) {
                NavigationStack {
                    DatePicker("To", selection: toBinding, displayedComponents: .date)
                        .datePickerStyle(.graphical)
                        .padding()
                        .navigationTitle("To")
                        .navigationBarTitleDisplayMode(.inline)
                        .toolbar {
                            ToolbarItem(placement: .topBarTrailing) {
                                Button("Done") { showToPicker = false }.bold()
                            }
                        }
                }
                .presentationDetents([.medium])
            }
        }
    }

    private func format(_ d: Date) -> String {
        let f = DateFormatter(); f.dateFormat = "d MMM"
        return f.string(from: d)
    }
}

private struct SeverityRangeRow: View {
    @Binding var range: ClosedRange<Int>

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("From \(range.lowerBound)")
                    .font(AuraType.subheadline)
                Spacer()
                Text("To \(range.upperBound)")
                    .font(AuraType.subheadline)
            }
            HStack {
                Stepper(value: Binding(
                    get: { range.lowerBound },
                    set: { range = $0...max($0, range.upperBound) }
                ), in: 1...10) {
                    Text("Min")
                }
                Stepper(value: Binding(
                    get: { range.upperBound },
                    set: { range = min($0, range.lowerBound)...$0 }
                ), in: 1...10) {
                    Text("Max")
                }
            }
        }
    }
}

#Preview {
    HistoryFilterSheet(
        filter: HistoryFilterModel(),
        availableTags: Catalog.contextTags
    )
}
