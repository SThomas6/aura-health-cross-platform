import SwiftUI

/// Row in the 30-day medication dose history feed. Pending rows show inline
/// "Snooze 15m" + "Taken" buttons; other statuses show their pill only.
struct HistoryEventRow: View {
    let medicationName: String
    let event: DoseEvent
    let onSnooze: () -> Void
    let onTaken: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(medicationName)
                        .font(AuraType.headline)
                    MonoText(scheduledLabel, font: AuraType.monoFootnote, color: AuraPalette.onSurfaceVariant)
                    if event.status == .snoozed {
                        Text("Snoozed until \(timeOnly(event.actedAt))")
                            .font(AuraType.caption)
                            .foregroundStyle(AuraPalette.onSurfaceVariant)
                    }
                }
                Spacer()
                StatusPill(status: event.status)
            }
            if event.status == .pending {
                HStack(spacing: 8) {
                    PillButton(symbol: "moon.zzz", title: "Snooze 15m", style: .outlined, action: onSnooze)
                    PillButton(symbol: "checkmark", title: "Taken", style: .filled, action: onTaken)
                }
            }
        }
        .padding(AuraSpacing.md)
        .background(
            RoundedRectangle(cornerRadius: AuraRadius.md, style: .continuous)
                .fill(AuraPalette.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: AuraRadius.md, style: .continuous)
                .strokeBorder(AuraPalette.outlineVariant.opacity(0.4), lineWidth: 0.5)
        )
    }

    private var scheduledLabel: String {
        let f = DateFormatter(); f.dateFormat = "d MMM · HH:mm"
        return f.string(from: event.scheduledAt)
    }
    private func timeOnly(_ d: Date) -> String {
        let f = DateFormatter(); f.dateFormat = "HH:mm"
        return f.string(from: d)
    }
}
