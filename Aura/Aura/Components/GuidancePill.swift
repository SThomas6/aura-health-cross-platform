import SwiftUI

/// CLEAR / SEEK ADVICE pill shown on AnalysisHistory rows and AnalysisDetail
/// hero. Mint for AllClear, error-tinted for Attention.
struct GuidancePill: View {
    let guidance: AnalysisGuidance
    var compact: Bool = false

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: iconName)
                .font(.caption2.bold())
            Text(label)
                .font(compact ? AuraType.monoMicro : AuraType.monoEyebrow)
                .tracking(0.8)
        }
        .foregroundStyle(foreground)
        .padding(.horizontal, compact ? 8 : 10)
        .padding(.vertical, compact ? 3 : 5)
        .background(Capsule().fill(background))
    }

    private var label: String {
        switch guidance {
        case .allClear: return "CLEAR"
        case .attention: return "SEEK ADVICE"
        }
    }
    private var iconName: String {
        switch guidance {
        case .allClear: return "checkmark.seal.fill"
        case .attention: return "exclamationmark.triangle.fill"
        }
    }
    private var foreground: Color {
        switch guidance {
        case .allClear: return AuraPalette.onPrimaryContainer
        case .attention: return AuraPalette.onErrorContainer
        }
    }
    private var background: Color {
        switch guidance {
        case .allClear: return AuraPalette.primaryContainer
        case .attention: return AuraPalette.errorContainer
        }
    }
}

#Preview {
    VStack(spacing: 12) {
        GuidancePill(guidance: .allClear)
        GuidancePill(guidance: .attention)
        GuidancePill(guidance: .allClear, compact: true)
        GuidancePill(guidance: .attention, compact: true)
    }
    .padding()
}
