import SwiftUI

/// Lightweight axis-label strip drawn under multi-series line charts.
/// Renders ~5 evenly-spaced labels formatted to the supplied range.
/// Avoids Swift Charts' default axis to keep dense charts readable.
struct AxisTimeLabels: View {
    let dates: [Date]
    let range: ChartTimeRange

    private var labels: [String] {
        guard !dates.isEmpty else { return [] }
        let count = min(dates.count, 5)
        let stride = max(1, dates.count / count)
        let picked = Swift.stride(from: 0, to: dates.count, by: stride).prefix(count)
        return picked.map { format(dates[$0]) }
    }

    var body: some View {
        HStack {
            ForEach(Array(labels.enumerated()), id: \.offset) { _, l in
                Text(l)
                    .font(AuraType.monoMicro)
                    .foregroundStyle(AuraPalette.onSurfaceVariant)
                    .frame(maxWidth: .infinity)
            }
        }
        .accessibilityHidden(true)
    }

    private func format(_ date: Date) -> String {
        let f = DateFormatter()
        switch range {
        case .day:        f.dateFormat = "ha"      // 9am
        case .week:       f.dateFormat = "EEEEE"   // M T W T F
        case .month:      f.dateFormat = "d MMM"
        case .sixMonths:  f.dateFormat = "MMM"
        case .year:       f.dateFormat = "MMM"
        }
        return f.string(from: date).uppercased()
    }
}

#Preview {
    let now = Date()
    let cal = Calendar.current
    return VStack(spacing: 16) {
        AxisTimeLabels(
            dates: (0..<14).reversed().map { cal.date(byAdding: .day, value: -$0, to: now)! },
            range: .week
        )
        AxisTimeLabels(
            dates: (0..<6).reversed().map { cal.date(byAdding: .month, value: -$0, to: now)! },
            range: .sixMonths
        )
        AxisTimeLabels(
            dates: (0..<24).reversed().map { cal.date(byAdding: .hour, value: -$0, to: now)! },
            range: .day
        )
    }
    .padding()
}
