import SwiftUI

/// Soft-shadowed rounded card. Use on Home / dashboard-style screens.
/// On iOS we keep shadows much more restrained than Material elevation.
struct SectionCard<Content: View>: View {
    var padding: CGFloat = AuraSpacing.md
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: AuraRadius.lg, style: .continuous)
                    .fill(AuraPalette.surface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: AuraRadius.lg, style: .continuous)
                    .strokeBorder(AuraPalette.outlineVariant.opacity(0.6), lineWidth: 0.5)
            )
            .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 2)
    }
}

/// Card with a leading SF Symbol icon and title — used for quick-action grids.
struct ActionCard: View {
    let symbol: String
    let title: String
    let subtitle: String?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: AuraSpacing.xs) {
                Image(systemName: symbol)
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(AuraPalette.primary)
                    .frame(width: 36, height: 36)
                    .background(
                        RoundedRectangle(cornerRadius: AuraRadius.sm, style: .continuous)
                            .fill(AuraPalette.primaryContainer.opacity(0.6))
                    )
                Text(title)
                    .font(AuraType.headline)
                    .foregroundStyle(AuraPalette.onSurface)
                if let subtitle {
                    Text(subtitle)
                        .font(AuraType.footnote)
                        .foregroundStyle(AuraPalette.onSurfaceVariant)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(AuraSpacing.md)
            .background(
                RoundedRectangle(cornerRadius: AuraRadius.lg, style: .continuous)
                    .fill(AuraPalette.surface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: AuraRadius.lg, style: .continuous)
                    .strokeBorder(AuraPalette.outlineVariant.opacity(0.6), lineWidth: 0.5)
            )
        }
        .buttonStyle(.plain)
    }
}

/// Pill-style chip for context tags (stress, poor sleep, etc.).
struct TagChip: View {
    let text: String
    var isSelected: Bool = false

    var body: some View {
        Text(text)
            .font(AuraType.footnote)
            .foregroundStyle(isSelected ? AuraPalette.onPrimary : AuraPalette.onSurfaceVariant)
            .padding(.horizontal, AuraSpacing.sm)
            .padding(.vertical, AuraSpacing.xxs + 2)
            .background(
                Capsule().fill(isSelected ? AuraPalette.primary : AuraPalette.surfaceVariant.opacity(0.5))
            )
    }
}
