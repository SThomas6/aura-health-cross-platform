import SwiftUI

/// Three-up info cards used on the HealthReport idle hero.
struct InfoCard: View {
    let symbol: String
    let title: String
    let message: String
    var tint: Color = AuraPalette.primary

    var body: some View {
        HStack(alignment: .top, spacing: AuraSpacing.sm) {
            ZStack {
                RoundedRectangle(cornerRadius: AuraRadius.sm, style: .continuous)
                    .fill(tint.opacity(0.18))
                Image(systemName: symbol)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(tint)
            }
            .frame(width: 40, height: 40)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(AuraType.headline)
                Text(message)
                    .font(AuraType.footnote)
                    .foregroundStyle(AuraPalette.onSurfaceVariant)
            }
        }
        .padding(AuraSpacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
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
