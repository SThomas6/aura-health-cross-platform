import SwiftUI

/// Tertiary-tinted card visible only on LogDetail when the log is still
/// ongoing. "End now" button stamps endAt = now (and offers Undo via
/// snackbar in Phase 5).
struct OngoingEndNowCard: View {
    let action: () -> Void

    var body: some View {
        HStack(alignment: .center, spacing: AuraSpacing.sm) {
            ZStack {
                Circle().fill(AuraPalette.tertiary.opacity(0.18))
                Image(systemName: "stopwatch")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(AuraPalette.tertiary)
            }
            .frame(width: 36, height: 36)
            VStack(alignment: .leading, spacing: 2) {
                Text("Still going?")
                    .font(AuraType.headline)
                Text("Tap to stamp the end time as now.")
                    .font(AuraType.footnote)
                    .foregroundStyle(AuraPalette.onSurfaceVariant)
            }
            Spacer()
            PillButton(symbol: "checkmark", title: "End now", style: .tonal, action: action)
        }
        .padding(AuraSpacing.md)
        .background(
            RoundedRectangle(cornerRadius: AuraRadius.lg, style: .continuous)
                .fill(AuraPalette.tertiaryContainer.opacity(0.4))
        )
    }
}

#Preview {
    OngoingEndNowCard(action: {})
        .padding()
        .background(AuraPalette.background)
}
