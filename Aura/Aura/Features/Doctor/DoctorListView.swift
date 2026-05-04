import SwiftUI

struct DoctorListView: View {
    @Environment(\.navigation) private var navigation
    @Environment(\.doctorVisitStore) private var doctorVisitStore
    @State private var pendingDelete: DoctorVisit? = nil

    private var visits: [DoctorVisit] { doctorVisitStore.visits }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AuraSpacing.sm) {
                if visits.isEmpty {
                    EmptyChartState(
                        title: "No visits logged yet",
                        message: "Add a doctor visit to track diagnoses and link the symptoms reviewed.",
                        symbol: "stethoscope",
                        ctaTitle: "Add visit",
                        ctaAction: {
                            navigation.doctorPath.append(DoctorDestination.editor(nil))
                        }
                    )
                    .padding(.top, AuraSpacing.xxl)
                } else {
                    ForEach(visits) { visit in
                        Button {
                            navigation.doctorPath.append(DoctorDestination.detail(visit))
                        } label: {
                            DoctorVisitCard(
                                visit: visit,
                                onDelete: { pendingDelete = visit }
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(.horizontal, AuraSpacing.screenHorizontal)
            .padding(.vertical, AuraSpacing.md)
        }
        .background(AuraPalette.background.ignoresSafeArea())
        .navigationTitle("Doctor visits")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    navigation.doctorPath.append(DoctorDestination.editor(nil))
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .confirmationDialog(
            "Delete this visit?",
            isPresented: Binding(
                get: { pendingDelete != nil },
                set: { if !$0 { pendingDelete = nil } }
            ),
            titleVisibility: .visible
        ) {
            Button("Delete", role: .destructive) {
                if let v = pendingDelete { doctorVisitStore.delete(v.id) }
                pendingDelete = nil
            }
            Button("Cancel", role: .cancel) { pendingDelete = nil }
        } message: {
            Text("Linked symptoms will be un-cleared and their diagnosis tags will be removed.")
        }
    }
}

private struct DoctorVisitCard: View {
    let visit: DoctorVisit
    let onDelete: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: AuraSpacing.sm) {
            ZStack {
                Circle().fill(AuraPalette.tertiary.opacity(0.18))
                Image(systemName: "stethoscope")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(AuraPalette.tertiary)
            }
            .frame(width: 40, height: 40)

            VStack(alignment: .leading, spacing: 4) {
                Text(visit.doctorName)
                    .font(AuraType.headline)
                    .foregroundStyle(AuraPalette.onSurface)
                MonoText(visitDate, font: AuraType.monoFootnote, color: AuraPalette.onSurfaceVariant)
                if !visit.summary.isEmpty {
                    Text(visit.summary)
                        .font(AuraType.subheadline)
                        .foregroundStyle(AuraPalette.onSurfaceVariant)
                        .lineLimit(2)
                        .padding(.top, 2)
                }
            }

            Spacer(minLength: 0)

            Button(action: onDelete) {
                Image(systemName: "trash")
                    .foregroundStyle(AuraPalette.error)
                    .padding(8)
            }
            .buttonStyle(.plain)
        }
        .padding(AuraSpacing.md)
        .background(
            RoundedRectangle(cornerRadius: AuraRadius.lg, style: .continuous)
                .fill(AuraPalette.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: AuraRadius.lg, style: .continuous)
                .strokeBorder(AuraPalette.outlineVariant.opacity(0.5), lineWidth: 0.5)
        )
    }

    private var visitDate: String {
        let f = DateFormatter(); f.dateFormat = "d MMM yyyy"
        return f.string(from: visit.visitDate)
    }
}
