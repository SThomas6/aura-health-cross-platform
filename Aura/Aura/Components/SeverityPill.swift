import SwiftUI

/// Compact severity indicator — colored dot + numeric score.
/// Scales down readably for use inside list rows.
struct SeverityPill: View {
    let severity: Int
    var compact: Bool = false

    var body: some View {
        HStack(spacing: compact ? 4 : 6) {
            Circle()
                .fill(AuraSeverity.color(for: severity))
                .frame(width: compact ? 8 : 10, height: compact ? 8 : 10)
            Text("\(severity)")
                .font(.system(.footnote, design: .rounded, weight: .semibold))
                .monospacedDigit()
                .foregroundStyle(AuraPalette.onSurface)
            if !compact {
                Text(AuraSeverity.label(for: severity))
                    .font(.caption)
                    .foregroundStyle(AuraPalette.onSurfaceVariant)
            }
        }
        .padding(.horizontal, compact ? 8 : 10)
        .padding(.vertical, compact ? 4 : 6)
        .background(
            Capsule().fill(AuraSeverity.tint(for: severity))
        )
    }
}

#Preview {
    VStack(spacing: 12) {
        ForEach([1, 3, 5, 7, 9, 10], id: \.self) { s in
            HStack {
                SeverityPill(severity: s)
                SeverityPill(severity: s, compact: true)
            }
        }
    }
    .padding()
}
