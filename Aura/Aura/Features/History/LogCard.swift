import SwiftUI

/// Card row for the History list. Surface with severity-edge stripe + symptom
/// title + mono timestamp + SeverityPill, plus optional description, tag flow
/// row, and medication line. Mirrors Android's `LogCard`.
struct LogCard: View {
    let log: SymptomLog

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            RoundedRectangle(cornerRadius: 2)
                .fill(AuraSeverity.color(for: log.severity))
                .frame(width: 4)

            VStack(alignment: .leading, spacing: AuraSpacing.xs) {
                HStack(alignment: .firstTextBaseline) {
                    Text(log.symptomName)
                        .font(AuraType.headline)
                        .foregroundStyle(AuraPalette.onSurface)
                    Spacer(minLength: 8)
                    SeverityPill(severity: log.severity, compact: true)
                }

                MonoText(timeText, font: AuraType.monoFootnote, color: AuraPalette.onSurfaceVariant)

                if !log.description.isEmpty {
                    Text(log.description)
                        .font(AuraType.subheadline)
                        .foregroundStyle(AuraPalette.onSurfaceVariant)
                        .lineLimit(2)
                }

                if !log.contextTags.isEmpty {
                    FlowLayout(spacing: 4) {
                        ForEach(log.contextTags.prefix(5), id: \.self) { tag in
                            Text(tag)
                                .font(AuraType.caption)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(Capsule().fill(AuraPalette.surfaceVariant.opacity(0.6)))
                                .foregroundStyle(AuraPalette.onSurfaceVariant)
                        }
                    }
                }

                if !log.medication.isEmpty {
                    HStack(spacing: 6) {
                        Image(systemName: "pills.fill")
                            .font(.caption)
                            .foregroundStyle(AuraPalette.onSurfaceVariant)
                        Text(log.medication)
                            .font(AuraType.footnote)
                            .foregroundStyle(AuraPalette.onSurfaceVariant)
                            .lineLimit(1)
                    }
                }
            }
            .padding(.horizontal, AuraSpacing.md)
            .padding(.vertical, AuraSpacing.sm)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: AuraRadius.lg, style: .continuous)
                .fill(AuraPalette.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: AuraRadius.lg, style: .continuous)
                .strokeBorder(AuraPalette.outlineVariant.opacity(0.5), lineWidth: 0.5)
        )
    }

    private var timeText: String {
        let f = DateFormatter()
        f.dateFormat = "d MMM yyyy · HH:mm"
        let start = f.string(from: log.startAt)
        if log.isOngoing { return "\(start) · ongoing" }
        if let end = log.endAt {
            let dcf = DateComponentsFormatter()
            dcf.allowedUnits = [.day, .hour, .minute]
            dcf.unitsStyle = .abbreviated
            dcf.maximumUnitCount = 2
            let d = dcf.string(from: log.startAt, to: end) ?? ""
            return "\(start) · \(d)"
        }
        return start
    }
}

#Preview {
    VStack(spacing: 12) {
        ForEach(MockData.symptomLogs.prefix(3)) { log in
            LogCard(log: log)
        }
    }
    .padding()
    .background(AuraPalette.background)
}
