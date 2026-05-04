import SwiftUI

/// Reusable navigation row primitive — leading icon-tile (44pt rounded square,
/// tinted), title + optional subtitle, trailing chevron. Used in:
/// - Home QuickActionCards (View history, Medications, Reports, Settings)
/// - Settings nav rows (Profile, Health data, Conditions)
/// - Onboarding permission rows
/// - Doctor visit cards
struct IconTileRow: View {
    let symbol: String
    let title: String
    var subtitle: String? = nil
    var tint: Color = AuraPalette.primary
    var trailingChevron: Bool = true

    var body: some View {
        HStack(spacing: AuraSpacing.md) {
            ZStack {
                RoundedRectangle(cornerRadius: AuraRadius.sm, style: .continuous)
                    .fill(tint.opacity(0.18))
                Image(systemName: symbol)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(tint)
            }
            .frame(width: 44, height: 44)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(AuraType.headline)
                    .foregroundStyle(AuraPalette.onSurface)
                if let subtitle {
                    Text(subtitle)
                        .font(AuraType.footnote)
                        .foregroundStyle(AuraPalette.onSurfaceVariant)
                        .lineLimit(2)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            if trailingChevron {
                Image(systemName: "chevron.right")
                    .font(.footnote.bold())
                    .foregroundStyle(AuraPalette.onSurfaceVariant)
            }
        }
        .padding(.horizontal, AuraSpacing.md)
        .padding(.vertical, AuraSpacing.sm)
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
    }
}

#Preview {
    VStack(spacing: 8) {
        Group {
            IconTileRow(symbol: "list.bullet.clipboard.fill", title: "View history", subtitle: "23 entries this month")
            IconTileRow(symbol: "pills.fill", title: "Medication reminders", subtitle: "2 active")
            IconTileRow(symbol: "doc.text.fill", title: "Generate health report", subtitle: "PDF for your GP", tint: AuraPalette.tertiary)
            IconTileRow(symbol: "gearshape.fill", title: "Settings", trailingChevron: false)
        }
        .background(
            RoundedRectangle(cornerRadius: AuraRadius.lg)
                .fill(AuraPalette.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: AuraRadius.lg)
                .strokeBorder(AuraPalette.outlineVariant.opacity(0.6), lineWidth: 0.5)
        )
    }
    .padding()
    .background(AuraPalette.background)
}
