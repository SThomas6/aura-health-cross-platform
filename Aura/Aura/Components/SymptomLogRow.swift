import SwiftUI

/// List row for a symptom log — used on History and Home recent-list.
/// Designed to match iOS grouped-list aesthetic with a leading severity bar.
struct SymptomLogRow: View {
    let log: SymptomLog

    var body: some View {
        HStack(alignment: .top, spacing: AuraSpacing.sm) {
            RoundedRectangle(cornerRadius: 2)
                .fill(AuraSeverity.color(for: log.severity))
                .frame(width: 4)

            VStack(alignment: .leading, spacing: AuraSpacing.xxs) {
                HStack(alignment: .firstTextBaseline) {
                    Text(log.symptomName)
                        .font(AuraType.headline)
                        .foregroundStyle(AuraPalette.onSurface)
                    Spacer()
                    SeverityPill(severity: log.severity, compact: true)
                }

                Text(timeRange)
                    .font(AuraType.footnote)
                    .foregroundStyle(AuraPalette.onSurfaceVariant)

                if !log.contextTags.isEmpty {
                    HStack(spacing: 4) {
                        ForEach(log.contextTags.prefix(3), id: \.self) { tag in
                            Text(tag)
                                .font(.caption2)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Capsule().fill(AuraPalette.surfaceVariant.opacity(0.6)))
                                .foregroundStyle(AuraPalette.onSurfaceVariant)
                        }
                    }
                    .padding(.top, 2)
                }
            }
        }
        .padding(.vertical, 4)
    }

    private var timeRange: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        let start = formatter.string(from: log.startAt)
        if log.isOngoing {
            return "\(start) · ongoing"
        }
        if let end = log.endAt {
            let durationFormatter = DateComponentsFormatter()
            durationFormatter.allowedUnits = [.hour, .minute]
            durationFormatter.unitsStyle = .abbreviated
            let duration = durationFormatter.string(from: log.startAt, to: end) ?? ""
            return "\(start) · \(duration)"
        }
        return start
    }
}
