import SwiftUI

/// LogSymptom severity hero — large mono numeric, severity-tinted, with a
/// gradient slider track and 10-segment snap-target row below. Mirrors the
/// Android `SeveritySlider`.
struct SeveritySliderHero: View {
    @Binding var severity: Double // 1...10

    private var clampedInt: Int { Int(severity.rounded()) }

    var body: some View {
        VStack(alignment: .leading, spacing: AuraSpacing.sm) {
            HStack(alignment: .firstTextBaseline) {
                EyebrowLabel("SEVERITY")
                Spacer()
                Text(AuraSeverity.label(for: clampedInt))
                    .font(AuraType.monoEyebrow)
                    .tracking(0.8)
                    .foregroundStyle(AuraSeverity.color(for: clampedInt))
            }

            HStack(alignment: .lastTextBaseline) {
                Text("\(clampedInt)")
                    .font(AuraType.monoSeverityHero)
                    .monospacedDigit()
                    .foregroundStyle(AuraSeverity.color(for: clampedInt))
                    .contentTransition(.numericText(value: severity))
                    .animation(.snappy(duration: 0.15), value: clampedInt)
                Text("/ 10")
                    .font(AuraType.monoEyebrow)
                    .tracking(0.8)
                    .foregroundStyle(AuraPalette.onSurfaceVariant)
                    .padding(.bottom, 12)
                Spacer()
            }

            // Gradient track behind a transparent slider so the thumb tints
            // to the severity colour.
            ZStack {
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: (1...10).map { AuraSeverity.color(for: $0) },
                            startPoint: .leading, endPoint: .trailing
                        )
                    )
                    .frame(height: 8)
                Slider(value: $severity, in: 1...10, step: 1)
                    .tint(.clear)
            }

            HStack(spacing: 0) {
                ForEach(1...10, id: \.self) { i in
                    Button {
                        severity = Double(i)
                    } label: {
                        Text("\(i)")
                            .font(AuraType.monoMicro)
                            .monospacedDigit()
                            .foregroundStyle(i == clampedInt
                                             ? .white
                                             : AuraPalette.onSurfaceVariant)
                            .frame(maxWidth: .infinity, minHeight: 28)
                            .background(
                                Capsule()
                                    .fill(i == clampedInt
                                          ? AuraSeverity.color(for: i)
                                          : .clear)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }

            HStack {
                Text("Mild")
                Spacer()
                Text("Moderate")
                Spacer()
                Text("Severe")
            }
            .font(AuraType.caption)
            .foregroundStyle(AuraPalette.onSurfaceVariant)
        }
    }
}

#Preview {
    @Previewable @State var s: Double = 6
    return SeveritySliderHero(severity: $s)
        .padding()
        .background(AuraPalette.background)
}
