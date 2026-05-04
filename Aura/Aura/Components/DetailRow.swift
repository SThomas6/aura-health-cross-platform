import SwiftUI

/// Label-on-top, value-below row used on LogDetail and other read-only
/// detail screens. Surface-variant tinted background, rounded.
struct DetailRow: View {
    let label: String
    let value: String
    var isMono: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(AuraType.footnote)
                .foregroundStyle(AuraPalette.onSurfaceVariant)
            Text(value)
                .font(isMono ? AuraType.monoBody : AuraType.body)
                .foregroundStyle(AuraPalette.onSurface)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(AuraSpacing.md)
        .background(
            RoundedRectangle(cornerRadius: AuraRadius.md, style: .continuous)
                .fill(AuraPalette.surfaceVariant.opacity(0.45))
        )
    }
}

#Preview {
    VStack(spacing: 8) {
        DetailRow(label: "Description", value: "Throbbing pain behind the right eye, sensitivity to light.")
        DetailRow(label: "Started", value: "1 May 2026 · 07:30", isMono: true)
        DetailRow(label: "Lasted", value: "2h 14m", isMono: true)
        DetailRow(label: "Medication", value: "Ibuprofen 400mg")
    }
    .padding()
    .background(AuraPalette.background)
}
