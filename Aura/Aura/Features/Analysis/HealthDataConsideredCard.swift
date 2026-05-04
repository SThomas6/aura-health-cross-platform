import SwiftUI

/// Mono chip row of metric short labels listing what health data the
/// AI saw on this run. Three states: nil (HealthKit not granted), empty
/// (no metrics enabled), populated.
struct HealthDataConsideredCard: View {
    let metrics: [String]?

    var body: some View {
        VStack(alignment: .leading, spacing: AuraSpacing.sm) {
            HStack {
                Text("Health data considered")
                    .font(AuraType.title3)
                Spacer()
                EyebrowLabel(stateLabel)
            }
            if let metrics, !metrics.isEmpty {
                FlowLayout(spacing: 6) {
                    ForEach(metrics, id: \.self) { m in
                        Text(m.uppercased())
                            .font(AuraType.monoEyebrow)
                            .tracking(0.6)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .foregroundStyle(AuraPalette.onPrimaryContainer)
                            .background(Capsule().fill(AuraPalette.primaryContainer))
                    }
                }
            } else {
                Text(emptyCopy)
                    .font(AuraType.footnote)
                    .foregroundStyle(AuraPalette.onSurfaceVariant)
            }
        }
        .padding(AuraSpacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: AuraRadius.lg, style: .continuous)
                .fill(AuraPalette.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: AuraRadius.lg, style: .continuous)
                .strokeBorder(AuraPalette.outlineVariant.opacity(0.5), lineWidth: 0.5)
        )
    }

    private var stateLabel: String {
        switch metrics {
        case .none: return "NOT GRANTED"
        case .some(let m) where m.isEmpty: return "NONE ENABLED"
        default: return "INCLUDED"
        }
    }
    private var emptyCopy: String {
        switch metrics {
        case .none: return "Apple Health access wasn't granted for this run."
        case .some(let m) where m.isEmpty: return "No metrics were enabled when this analysis ran."
        default: return ""
        }
    }
}
