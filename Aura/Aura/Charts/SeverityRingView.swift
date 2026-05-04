import SwiftUI

/// Circular ring showing the average severity over a window.
/// Replaces the Android `SeverityRing` Canvas drawing.
///
/// - Parameters:
///   - average: 0...10 (or nil for empty state)
///   - subtitle: e.g. "AVG" or "AVG SEVERITY"
struct SeverityRingView: View {
    let average: Double?
    var subtitle: String = "AVG"
    var diameter: CGFloat = 96
    var lineWidth: CGFloat = 10

    var body: some View {
        ZStack {
            Circle()
                .stroke(AuraPalette.surfaceVariant.opacity(0.6), lineWidth: lineWidth)
            if let average {
                Circle()
                    .trim(from: 0, to: CGFloat(min(max(average, 0), 10) / 10))
                    .stroke(
                        ringColor(for: average),
                        style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .animation(.easeOut(duration: 0.6), value: average)
            }
            VStack(spacing: 2) {
                if let average {
                    Text(formatted(average))
                        .font(.system(size: diameter * 0.36, weight: .bold, design: .monospaced))
                        .monospacedDigit()
                        .foregroundStyle(ringColor(for: average))
                } else {
                    Text("—")
                        .font(.system(size: diameter * 0.36, weight: .bold, design: .monospaced))
                        .foregroundStyle(AuraPalette.onSurfaceVariant)
                }
                Text(subtitle)
                    .eyebrowStyle()
                    .foregroundStyle(AuraPalette.onSurfaceVariant)
            }
        }
        .frame(width: diameter, height: diameter)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
    }

    private func ringColor(for value: Double) -> Color {
        AuraSeverity.color(for: Int(value.rounded()))
    }

    private func formatted(_ v: Double) -> String {
        if v == floor(v) { return String(Int(v)) }
        return String(format: "%.1f", v)
    }

    private var accessibilityText: String {
        guard let average else { return "Average severity, no data" }
        return "Average severity \(formatted(average)) out of 10"
    }
}

#Preview {
    VStack(spacing: 24) {
        HStack(spacing: 24) {
            SeverityRingView(average: 2.5)
            SeverityRingView(average: 5.0)
            SeverityRingView(average: 8.4)
        }
        SeverityRingView(average: nil)
        SeverityRingView(average: 7, diameter: 140, lineWidth: 14)
    }
    .padding()
    .background(AuraPalette.background)
}
