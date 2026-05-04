import SwiftUI

/// Read-only diagnosis card on DoctorVisitDetail.
struct DiagnosisCard: View {
    let diagnosis: DoctorDiagnosis
    let linkedLogs: [SymptomLog]
    let onLogTap: (SymptomLog) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: AuraSpacing.sm) {
            Text(diagnosis.label.isEmpty ? "(unlabelled issue)" : diagnosis.label)
                .font(AuraType.headline)
                .foregroundStyle(AuraPalette.onSurface)

            if !diagnosis.notes.isEmpty {
                Text(diagnosis.notes)
                    .font(AuraType.subheadline)
                    .foregroundStyle(AuraPalette.onSurfaceVariant)
            }

            if linkedLogs.isEmpty {
                Text("No related symptoms linked.")
                    .font(AuraType.footnote)
                    .foregroundStyle(AuraPalette.onSurfaceVariant)
                    .italic()
            } else {
                VStack(spacing: 4) {
                    ForEach(linkedLogs) { log in
                        Button { onLogTap(log) } label: {
                            HStack(spacing: 8) {
                                RoundedRectangle(cornerRadius: 2)
                                    .fill(AuraSeverity.color(for: log.severity))
                                    .frame(width: 3, height: 24)
                                Text(log.symptomName)
                                    .font(AuraType.subheadline)
                                    .foregroundStyle(AuraPalette.onSurface)
                                Spacer()
                                MonoText(shortDate(log.startAt),
                                         font: AuraType.monoMicro,
                                         color: AuraPalette.onSurfaceVariant)
                                Image(systemName: "chevron.right")
                                    .font(.caption2.bold())
                                    .foregroundStyle(AuraPalette.onSurfaceVariant)
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 6)
                            .background(
                                RoundedRectangle(cornerRadius: AuraRadius.sm)
                                    .fill(AuraPalette.surface)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(AuraSpacing.md)
        .background(
            RoundedRectangle(cornerRadius: AuraRadius.lg, style: .continuous)
                .fill(AuraPalette.surfaceVariant.opacity(0.45))
        )
    }

    private func shortDate(_ d: Date) -> String {
        let f = DateFormatter(); f.dateFormat = "d MMM"
        return f.string(from: d)
    }
}
