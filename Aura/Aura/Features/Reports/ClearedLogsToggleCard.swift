import SwiftUI

struct ClearedLogsToggleCard: View {
    @Binding var include: Bool
    let hiddenCount: Int

    var body: some View {
        HStack(alignment: .top, spacing: AuraSpacing.sm) {
            Image(systemName: include ? "eye" : "eye.slash")
                .foregroundStyle(AuraPalette.tertiary)
                .frame(width: 36, height: 36)
                .background(
                    RoundedRectangle(cornerRadius: AuraRadius.sm)
                        .fill(AuraPalette.tertiary.opacity(0.18))
                )

            VStack(alignment: .leading, spacing: 2) {
                Text("Include doctor-cleared symptoms")
                    .font(AuraType.headline)
                Text(include
                     ? "Cleared episodes will appear in the report."
                     : "\(hiddenCount) cleared episode\(hiddenCount == 1 ? "" : "s") will be hidden.")
                    .font(AuraType.footnote)
                    .foregroundStyle(AuraPalette.onSurfaceVariant)
            }
            Spacer()
            Toggle("", isOn: $include).labelsHidden().tint(AuraPalette.primary)
        }
        .padding(AuraSpacing.md)
        .background(
            RoundedRectangle(cornerRadius: AuraRadius.md, style: .continuous)
                .fill(AuraPalette.surfaceVariant.opacity(0.45))
        )
    }
}
