import SwiftUI

struct AppearanceCard: View {
    @Binding var mode: ThemeMode

    enum ThemeMode: String, CaseIterable, Identifiable {
        case system = "System", light = "Light", dark = "Dark"
        var id: String { rawValue }
        var symbol: String {
            switch self {
            case .system: "circle.lefthalf.filled"
            case .light: "sun.max.fill"
            case .dark: "moon.fill"
            }
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: AuraSpacing.sm) {
            Text("Appearance")
                .font(AuraType.title3)
            HStack(spacing: 0) {
                ForEach(ThemeMode.allCases) { m in
                    Button { mode = m } label: {
                        VStack(spacing: 4) {
                            Image(systemName: mode == m ? "checkmark" : m.symbol)
                                .font(.system(size: 16, weight: .semibold))
                            Text(m.rawValue)
                                .font(AuraType.footnote)
                        }
                        .foregroundStyle(mode == m
                                         ? AuraPalette.onPrimary
                                         : AuraPalette.onSurfaceVariant)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: AuraRadius.sm, style: .continuous)
                                .fill(mode == m ? AuraPalette.primary : Color.clear)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(4)
            .background(
                RoundedRectangle(cornerRadius: AuraRadius.md, style: .continuous)
                    .fill(AuraPalette.surfaceVariant.opacity(0.45))
            )
        }
    }
}
