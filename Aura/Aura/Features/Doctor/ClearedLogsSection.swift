import SwiftUI

/// "Reviewed & cleared" section on DoctorVisitDetail. Lists symptom logs the
/// doctor explicitly cleared at this visit; the AI excludes these from
/// future analyses.
struct ClearedLogsSection: View {
    let logs: [SymptomLog]
    let onLogTap: (SymptomLog) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: AuraSpacing.sm) {
            Text("Reviewed & cleared")
                .font(AuraType.title3)
                .foregroundStyle(AuraPalette.onBackground)
            Text("The AI fully ignores these in future analyses.")
                .font(AuraType.footnote)
                .foregroundStyle(AuraPalette.onSurfaceVariant)

            if logs.isEmpty {
                Text("No symptoms marked as cleared.")
                    .font(AuraType.subheadline)
                    .foregroundStyle(AuraPalette.onSurfaceVariant)
                    .padding(AuraSpacing.md)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: AuraRadius.md, style: .continuous)
                            .fill(AuraPalette.surfaceVariant.opacity(0.45))
                    )
            } else {
                VStack(spacing: 4) {
                    ForEach(logs) { log in
                        Button { onLogTap(log) } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "checkmark.seal.fill")
                                    .foregroundStyle(AuraPalette.primary)
                                Text(log.symptomName)
                                    .font(AuraType.subheadline)
                                    .foregroundStyle(AuraPalette.onSurface)
                                Spacer()
                                SeverityPill(severity: log.severity, compact: true)
                                Image(systemName: "chevron.right")
                                    .font(.caption2.bold())
                                    .foregroundStyle(AuraPalette.onSurfaceVariant)
                            }
                            .padding(.horizontal, AuraSpacing.md)
                            .padding(.vertical, AuraSpacing.sm)
                            .background(
                                RoundedRectangle(cornerRadius: AuraRadius.md)
                                    .fill(AuraPalette.surface)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}
