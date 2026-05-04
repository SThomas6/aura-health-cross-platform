import SwiftUI

/// Small circular count chip used next to section headers ("Ongoing (3)").
/// Surface-variant background; mono digit; min width so single/double digits
/// stay visually balanced.
struct SectionCountChip: View {
    let count: Int

    var body: some View {
        Text("\(count)")
            .font(AuraType.monoMicro)
            .monospacedDigit()
            .foregroundStyle(AuraPalette.onSurfaceVariant)
            .frame(minWidth: 22, minHeight: 22)
            .padding(.horizontal, 4)
            .background(Capsule().fill(AuraPalette.surfaceVariant.opacity(0.6)))
    }
}

#Preview {
    HStack(spacing: 12) {
        SectionCountChip(count: 1)
        SectionCountChip(count: 7)
        SectionCountChip(count: 23)
        SectionCountChip(count: 142)
    }
    .padding()
}
