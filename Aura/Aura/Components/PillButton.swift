import SwiftUI

/// Pill-shaped button with leading SF Symbol and label text. Used for
/// date/time pickers (LogSymptom date pill + time pill), the Home hero
/// "Log" CTA, History "Log" extended FAB equivalent, and one-off date in
/// medication editor.
struct PillButton: View {
    let symbol: String?
    let title: String
    var style: Style = .filled
    let action: () -> Void

    enum Style { case filled, tonal, outlined, white }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let symbol {
                    Image(systemName: symbol)
                        .font(.subheadline.weight(.semibold))
                }
                Text(title)
                    .font(AuraType.headline)
            }
            .foregroundStyle(foreground)
            .padding(.horizontal, AuraSpacing.md)
            .padding(.vertical, 10)
            .background(
                Capsule().fill(background)
            )
            .overlay(
                Capsule().strokeBorder(border, lineWidth: borderWidth)
            )
        }
        .buttonStyle(.plain)
    }

    private var foreground: Color {
        switch style {
        case .filled:   return AuraPalette.onPrimary
        case .tonal:    return AuraPalette.onPrimaryContainer
        case .outlined: return AuraPalette.primary
        case .white:    return AuraPalette.primary
        }
    }
    private var background: Color {
        switch style {
        case .filled:   return AuraPalette.primary
        case .tonal:    return AuraPalette.primaryContainer
        case .outlined: return .clear
        case .white:    return Color.white
        }
    }
    private var border: Color {
        switch style {
        case .outlined: return AuraPalette.primary
        default: return .clear
        }
    }
    private var borderWidth: CGFloat {
        switch style {
        case .outlined: return 1
        default: return 0
        }
    }
}

#Preview {
    VStack(spacing: 12) {
        PillButton(symbol: "plus.circle.fill", title: "Log a symptom", style: .filled, action: {})
        PillButton(symbol: "calendar", title: "1 May 2026", style: .tonal, action: {})
        PillButton(symbol: "clock", title: "09:30", style: .tonal, action: {})
        PillButton(symbol: nil, title: "Pick symptoms", style: .outlined, action: {})
        PillButton(symbol: "plus", title: "Log", style: .white, action: {})
    }
    .padding()
    .background(AuraPalette.background)
}
