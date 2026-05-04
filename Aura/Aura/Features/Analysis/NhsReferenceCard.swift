import SwiftUI

/// Bold red-tinted disclaimer card. Always shown on AnalysisDetail.
/// Reminds the user this is informational only and to call 111/999 in real
/// emergencies.
struct NhsReferenceCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: AuraSpacing.xs) {
            HStack(spacing: 6) {
                Image(systemName: "cross.circle.fill")
                    .foregroundStyle(AuraPalette.error)
                Text("Not a diagnosis — check the NHS for full symptom information")
                    .font(AuraType.headline)
                    .foregroundStyle(AuraPalette.onErrorContainer)
            }
            Text("Aura's insights help you spot patterns. They are not medical advice. For urgent symptoms call 999. For non-urgent advice call 111 or visit nhs.uk.")
                .font(AuraType.subheadline)
                .foregroundStyle(AuraPalette.onErrorContainer)
        }
        .padding(AuraSpacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: AuraRadius.lg, style: .continuous)
                .fill(AuraPalette.errorContainer.opacity(0.6))
        )
    }
}
