import SwiftUI

/// Visible radio-button row group for biological sex (matches Android, vs the
/// hidden iOS Picker wheel).
struct SexRadioGroup: View {
    @Binding var value: BiologicalSex

    var body: some View {
        VStack(spacing: 1) {
            ForEach(BiologicalSex.allCases, id: \.self) { sex in
                Button {
                    value = sex
                } label: {
                    HStack {
                        Image(systemName: value == sex ? "largecircle.fill.circle" : "circle")
                            .foregroundStyle(value == sex ? AuraPalette.primary : AuraPalette.onSurfaceVariant)
                        Text(sex.displayName)
                            .font(AuraType.body)
                            .foregroundStyle(AuraPalette.onSurface)
                        Spacer()
                    }
                    .padding(AuraSpacing.md)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                if sex != BiologicalSex.allCases.last {
                    Divider().padding(.leading, 44)
                }
            }
        }
        .background(
            RoundedRectangle(cornerRadius: AuraRadius.md, style: .continuous)
                .fill(AuraPalette.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: AuraRadius.md, style: .continuous)
                .strokeBorder(AuraPalette.outlineVariant.opacity(0.5), lineWidth: 0.5)
        )
    }
}
