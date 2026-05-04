import SwiftUI

/// Hero card at the top of LogDetail. Severity-tinted gradient (ink → primary
/// → severity color), eyebrow + symptom name + start label + duration pill on
/// the left, large white severity numeral + "/ 10" on the right.
struct SeverityHeroCard: View {
    let log: SymptomLog

    var body: some View {
        ZStack(alignment: .leading) {
            HeroGradientBackground(variant: .severity(log.severity))

            HStack(alignment: .center, spacing: AuraSpacing.md) {
                VStack(alignment: .leading, spacing: AuraSpacing.xs) {
                    EyebrowLabel("SYMPTOM", color: .white.opacity(0.85))
                    Text(log.symptomName)
                        .font(AuraType.title2)
                        .foregroundStyle(.white)
                    MonoText(startLabel,
                             font: AuraType.monoFootnote,
                             color: .white.opacity(0.85))
                    durationPill
                }
                Spacer(minLength: AuraSpacing.sm)

                VStack(alignment: .trailing, spacing: 0) {
                    Text("\(log.severity)")
                        .font(AuraType.monoHeroLarge)
                        .foregroundStyle(.white)
                        .monospacedDigit()
                    Text("/ 10")
                        .font(AuraType.monoEyebrow)
                        .tracking(0.8)
                        .foregroundStyle(.white.opacity(0.75))
                }
            }
            .padding(AuraSpacing.lg)
        }
        .clipShape(RoundedRectangle(cornerRadius: AuraRadius.xl, style: .continuous))
    }

    private var startLabel: String {
        let f = DateFormatter()
        f.dateFormat = "d MMM yyyy · HH:mm"
        return f.string(from: log.startAt)
    }

    @ViewBuilder
    private var durationPill: some View {
        if log.isOngoing {
            HStack(spacing: 6) {
                Circle().fill(.white.opacity(0.85)).frame(width: 6, height: 6)
                Text("ONGOING")
                    .font(AuraType.monoEyebrow)
                    .tracking(0.8)
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(Capsule().fill(.white.opacity(0.18)))
        } else if let end = log.endAt {
            Text("Lasted \(durationText(start: log.startAt, end: end))")
                .font(AuraType.monoFootnote)
                .foregroundStyle(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(Capsule().fill(.white.opacity(0.18)))
        }
    }

    private func durationText(start: Date, end: Date) -> String {
        let dcf = DateComponentsFormatter()
        dcf.allowedUnits = [.day, .hour, .minute]
        dcf.unitsStyle = .abbreviated
        dcf.maximumUnitCount = 2
        return dcf.string(from: start, to: end) ?? "—"
    }
}

#Preview {
    VStack(spacing: 12) {
        SeverityHeroCard(log: MockData.symptomLogs[0])
        SeverityHeroCard(log: MockData.symptomLogs[1])
        SeverityHeroCard(log: MockData.symptomLogs[3])
    }
    .padding()
    .background(AuraPalette.background)
}
