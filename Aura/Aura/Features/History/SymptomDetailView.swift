import SwiftUI

struct SymptomDetailView: View {
    let log: SymptomLog
    @Environment(\.dismiss) private var dismiss
    @Environment(\.navigation) private var navigation
    @Environment(\.symptomStore) private var symptomStore

    @State private var showEditSheet = false
    @State private var showDeleteConfirm = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AuraSpacing.section) {
                if let badgeState = doctorBadgeState {
                    DoctorAnnotationBadge(state: badgeState) {
                        // Cross-tab push to Doctor visit detail. Wired when
                        // real diagnosis links land in Phase 2.
                    }
                }
                if log.isOngoing {
                    OngoingEndNowCard(action: {})
                }

                SeverityHeroCard(log: log)

                detailRows
                if !log.contextTags.isEmpty {
                    contextSection
                }
                if !log.notes.isEmpty {
                    DetailRow(label: "Notes", value: log.notes)
                }
                if let location = log.locationName {
                    DetailRow(label: "Approximate location", value: location)
                }
                photoGallerySection
                environmentSection
                actionButtons
            }
            .padding(.horizontal, AuraSpacing.screenHorizontal)
            .padding(.top, AuraSpacing.xs)
            .padding(.bottom, AuraSpacing.xxl)
        }
        .background(AuraPalette.background.ignoresSafeArea())
        .navigationTitle("Episode")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showEditSheet) {
            NavigationStack { LogSymptomView(editing: log) }
        }
        .confirmationDialog("Delete this episode?", isPresented: $showDeleteConfirm, titleVisibility: .visible) {
            Button("Delete", role: .destructive) {
                symptomStore.delete(log.id)
                dismiss()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This permanently removes the entry and any attached photos.")
        }
    }

    // MARK: - Detail rows

    private var detailRows: some View {
        VStack(spacing: AuraSpacing.xs) {
            if !log.description.isEmpty {
                DetailRow(label: "Description", value: log.description)
            }
            DetailRow(label: "Started",
                      value: timestamp(log.startAt),
                      isMono: true)
            if let end = log.endAt {
                DetailRow(label: "Ended", value: timestamp(end), isMono: true)
            }
            if !log.medication.isEmpty {
                DetailRow(label: "Medication", value: log.medication)
            }
        }
    }

    // MARK: - Context

    private var contextSection: some View {
        VStack(alignment: .leading, spacing: AuraSpacing.xs) {
            Text("Context")
                .font(AuraType.footnote)
                .foregroundStyle(AuraPalette.onSurfaceVariant)
            FlowLayout(spacing: 6) {
                ForEach(log.contextTags, id: \.self) { tag in
                    TagChip(text: tag)
                }
            }
        }
    }

    // MARK: - Environment

    private var environmentSection: some View {
        Group {
            if hasEnvironmental {
                VStack(alignment: .leading, spacing: AuraSpacing.sm) {
                    Text("Environmental conditions")
                        .font(AuraType.title3)
                        .foregroundStyle(AuraPalette.onBackground)
                    VStack(spacing: AuraSpacing.xs) {
                        if let weather = log.weatherDescription {
                            DetailRow(label: "Weather", value: weather)
                        }
                        if let temp = log.temperatureCelsius {
                            DetailRow(label: "Temperature",
                                      value: String(format: "%.1f °C", temp),
                                      isMono: true)
                        }
                        if let humidity = log.humidityPercent {
                            DetailRow(label: "Humidity", value: "\(humidity)%", isMono: true)
                        }
                        if let pressure = log.pressureHpa {
                            DetailRow(label: "Pressure",
                                      value: String(format: "%.0f hPa", pressure),
                                      isMono: true)
                        }
                        if let aqi = log.airQualityIndex {
                            DetailRow(label: "Air quality",
                                      value: "AQI \(aqi)",
                                      isMono: true)
                        }
                    }
                }
            }
        }
    }

    // MARK: - Photos (placeholder; real PhotoKit wiring in Phase 3)

    private var photoGallerySection: some View {
        VStack(alignment: .leading, spacing: AuraSpacing.sm) {
            Text("Photos")
                .font(AuraType.footnote)
                .foregroundStyle(AuraPalette.onSurfaceVariant)
            if log.photoIds.isEmpty {
                HStack {
                    Image(systemName: "camera")
                        .foregroundStyle(AuraPalette.onSurfaceVariant)
                    Text("No photos attached.")
                        .font(AuraType.subheadline)
                        .foregroundStyle(AuraPalette.onSurfaceVariant)
                    Spacer()
                }
                .padding(AuraSpacing.md)
                .background(
                    RoundedRectangle(cornerRadius: AuraRadius.md, style: .continuous)
                        .fill(AuraPalette.surfaceVariant.opacity(0.45))
                )
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(log.photoIds, id: \.self) { _ in
                            RoundedRectangle(cornerRadius: AuraRadius.md, style: .continuous)
                                .fill(AuraPalette.surfaceVariant.opacity(0.6))
                                .frame(width: 100, height: 100)
                                .overlay(
                                    Image(systemName: "photo")
                                        .font(.title2)
                                        .foregroundStyle(AuraPalette.onSurfaceVariant)
                                )
                        }
                    }
                }
                .scrollClipDisabled()
            }
        }
    }

    // MARK: - Action buttons

    private var actionButtons: some View {
        VStack(spacing: AuraSpacing.sm) {
            Button {
                showEditSheet = true
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "pencil")
                    Text("Edit")
                }
                .font(AuraType.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
            }
            .buttonStyle(.borderedProminent)
            .tint(AuraPalette.primary)

            Button(role: .destructive) {
                showDeleteConfirm = true
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "trash")
                    Text("Delete")
                }
                .font(AuraType.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
            }
            .buttonStyle(.bordered)
            .tint(AuraPalette.error)
        }
        .padding(.top, AuraSpacing.sm)
    }

    // MARK: - Helpers

    private func timestamp(_ d: Date) -> String {
        let f = DateFormatter(); f.dateFormat = "d MMM yyyy · HH:mm"
        return f.string(from: d)
    }

    private var hasEnvironmental: Bool {
        log.weatherDescription != nil || log.temperatureCelsius != nil
            || log.humidityPercent != nil || log.pressureHpa != nil
            || log.airQualityIndex != nil
    }

    /// Mock placeholder. Real link to DoctorVisit in Phase 2.
    private var doctorBadgeState: DoctorAnnotationBadge.State? {
        // Show on the Migraine log just so we can see the design.
        if log.symptomName.lowercased().contains("migraine") {
            return .linkedToDiagnosis(label: "Chronic migraine", doctorName: "Dr. Aisha Patel")
        }
        return nil
    }
}

#Preview {
    NavigationStack {
        SymptomDetailView(log: MockData.symptomLogs[0])
    }
    .environment(\.navigation, NavigationCoordinator())
}
