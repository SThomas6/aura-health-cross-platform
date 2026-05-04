import SwiftUI

/// Error-container card with a bullet list of validation failures.
/// Used at the top of forms (LogSymptom, MedicationEditor, DoctorVisitEditor).
struct ErrorBanner: View {
    let errors: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(AuraPalette.error)
                Text("Please fix the following")
                    .font(AuraType.headline)
                    .foregroundStyle(AuraPalette.onErrorContainer)
            }
            ForEach(errors, id: \.self) { e in
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text("•")
                        .foregroundStyle(AuraPalette.error)
                    Text(e)
                        .font(AuraType.subheadline)
                        .foregroundStyle(AuraPalette.onErrorContainer)
                }
            }
        }
        .padding(AuraSpacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: AuraRadius.md, style: .continuous)
                .fill(AuraPalette.errorContainer.opacity(0.6))
        )
    }
}

#Preview {
    ErrorBanner(errors: ["Pick a symptom", "End time must be after start time"])
        .padding()
}
