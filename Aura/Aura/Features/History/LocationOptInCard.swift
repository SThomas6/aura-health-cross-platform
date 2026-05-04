import SwiftUI

/// Location opt-in card on LogSymptom — pin icon + title + privacy explainer
/// + Toggle + saved-location preview after first capture. Real CoreLocation
/// wiring lands in Phase 3; this is the UI placeholder.
struct LocationOptInCard: View {
    @Binding var includeLocation: Bool
    var capturedPlaceName: String? = nil

    var body: some View {
        HStack(alignment: .top, spacing: AuraSpacing.sm) {
            ZStack {
                Circle().fill(AuraPalette.tertiary.opacity(0.18))
                Image(systemName: "location.fill")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(AuraPalette.tertiary)
            }
            .frame(width: 36, height: 36)

            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline) {
                    Text("Capture location & weather")
                        .font(AuraType.headline)
                    Spacer()
                    Toggle("", isOn: $includeLocation)
                        .labelsHidden()
                        .tint(AuraPalette.primary)
                }
                Text("Aura uses this only to spot environmental patterns. Location is captured once when you save — never tracked.")
                    .font(AuraType.footnote)
                    .foregroundStyle(AuraPalette.onSurfaceVariant)
                if includeLocation, let name = capturedPlaceName {
                    HStack(spacing: 4) {
                        Image(systemName: "mappin.and.ellipse")
                            .font(.caption2)
                        Text("Saved location: \(name)")
                            .font(AuraType.caption)
                    }
                    .foregroundStyle(AuraPalette.onSurfaceVariant)
                }
            }
        }
        .padding(AuraSpacing.md)
        .background(
            RoundedRectangle(cornerRadius: AuraRadius.md, style: .continuous)
                .fill(AuraPalette.surfaceVariant.opacity(0.45))
        )
    }
}

#Preview {
    @Previewable @State var on = true
    return VStack {
        LocationOptInCard(includeLocation: $on, capturedPlaceName: "London, UK")
        LocationOptInCard(includeLocation: .constant(false))
    }
    .padding()
    .background(AuraPalette.background)
}
