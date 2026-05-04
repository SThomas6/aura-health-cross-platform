import SwiftUI

/// Status pill for the medication 30-day dose history feed.
/// Pending / Snoozed / Taken / Missed each have a distinct color treatment.
struct StatusPill: View {
    let status: DoseStatus

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: iconName)
                .font(.caption2.bold())
            Text(status.rawValue.uppercased())
                .font(AuraType.monoEyebrow)
                .tracking(0.6)
        }
        .foregroundStyle(foreground)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Capsule().fill(background))
    }

    private var iconName: String {
        switch status {
        case .pending: return "clock"
        case .taken: return "checkmark"
        case .snoozed: return "moon.zzz"
        case .missed: return "xmark"
        }
    }
    private var foreground: Color {
        switch status {
        case .pending: return AuraPalette.onTertiaryContainer
        case .taken: return AuraPalette.onPrimaryContainer
        case .snoozed: return AuraPalette.onSecondaryContainer
        case .missed: return AuraPalette.onErrorContainer
        }
    }
    private var background: Color {
        switch status {
        case .pending: return AuraPalette.tertiaryContainer
        case .taken: return AuraPalette.primaryContainer
        case .snoozed: return AuraPalette.secondaryContainer
        case .missed: return AuraPalette.errorContainer
        }
    }
}

#Preview {
    VStack(spacing: 12) {
        ForEach([DoseStatus.pending, .taken, .snoozed, .missed], id: \.self) { s in
            StatusPill(status: s)
        }
    }
    .padding()
}
