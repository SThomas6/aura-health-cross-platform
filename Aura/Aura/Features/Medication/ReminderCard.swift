import SwiftUI

/// Medication reminder card on the list screen. Inline switch + next-fire
/// timestamp + Edit/Delete inline buttons.
struct ReminderCard: View {
    let reminder: MedicationReminder
    let onToggle: (Bool) -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: AuraSpacing.sm) {
            HStack(alignment: .top) {
                ZStack {
                    RoundedRectangle(cornerRadius: AuraRadius.sm, style: .continuous)
                        .fill(AuraPalette.primary.opacity(0.18))
                    Image(systemName: "pills.fill")
                        .foregroundStyle(AuraPalette.primary)
                }
                .frame(width: 36, height: 36)

                VStack(alignment: .leading, spacing: 2) {
                    Text(reminder.name)
                        .font(AuraType.headline)
                    Text(reminder.dosage)
                        .font(AuraType.footnote)
                        .foregroundStyle(AuraPalette.onSurfaceVariant)
                }
                Spacer()
                Toggle("", isOn: Binding(
                    get: { reminder.enabled },
                    set: onToggle
                ))
                .labelsHidden()
                .tint(AuraPalette.primary)
            }

            HStack(spacing: 6) {
                Image(systemName: "clock")
                    .font(.caption)
                    .foregroundStyle(AuraPalette.onSurfaceVariant)
                MonoText(scheduleText, font: AuraType.monoFootnote, color: AuraPalette.onSurfaceVariant)
            }

            HStack(spacing: AuraSpacing.md) {
                Button("Edit", action: onEdit)
                    .font(AuraType.footnote)
                    .foregroundStyle(AuraPalette.primary)
                Spacer()
                Button("Delete", role: .destructive, action: onDelete)
                    .font(AuraType.footnote)
            }
        }
        .padding(AuraSpacing.md)
        .background(
            RoundedRectangle(cornerRadius: AuraRadius.lg, style: .continuous)
                .fill(AuraPalette.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: AuraRadius.lg, style: .continuous)
                .strokeBorder(AuraPalette.outlineVariant.opacity(0.5), lineWidth: 0.5)
        )
    }

    private var scheduleText: String {
        let timeString = String(format: "%02d:%02d",
                                reminder.timeOfDayMinutes / 60,
                                reminder.timeOfDayMinutes % 60)
        switch reminder.frequency {
        case .daily: return "Daily at \(timeString)"
        case .weekly(let days):
            let names = ["MON","TUE","WED","THU","FRI","SAT","SUN"]
            let abbrev = days.sorted().compactMap { (1...7).contains($0) ? names[$0-1] : nil }.joined(separator: " ")
            return "\(abbrev) at \(timeString)"
        case .oneOff(let date):
            let f = DateFormatter(); f.dateFormat = "d MMM 'at' HH:mm"
            return "Once · \(f.string(from: date))"
        }
    }
}
