import SwiftUI

/// 7-day bar chart with rounded vertical-gradient bars and stroked-outline
/// empty bars. Matches the Android `TrendChart` Canvas drawing.
///
/// `counts` indexes are oldest-first: index 0 is 6 days ago, index 6 is today.
struct SevenDayBarChart: View {
    let counts: [Int]
    var barWidth: CGFloat = 22
    var height: CGFloat = 140

    private var peak: Int { max(counts.max() ?? 0, 1) }

    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            ForEach(Array(counts.enumerated()), id: \.offset) { _, count in
                BarColumn(
                    count: count,
                    peak: peak,
                    barWidth: barWidth,
                    columnHeight: height
                )
            }
        }
        .frame(height: height)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Last 7 days, total \(counts.reduce(0, +)) entries")
    }
}

private struct BarColumn: View {
    let count: Int
    let peak: Int
    let barWidth: CGFloat
    let columnHeight: CGFloat

    var body: some View {
        let fraction = peak == 0 ? 0 : CGFloat(count) / CGFloat(peak)
        let height = max(columnHeight * fraction, count == 0 ? 12 : 14)

        ZStack(alignment: .bottom) {
            // Frame placeholder so empty bars have visual presence
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .strokeBorder(AuraPalette.outlineVariant.opacity(0.5), lineWidth: 1)
                .frame(width: barWidth, height: 12)
                .opacity(count == 0 ? 1 : 0)

            if count > 0 {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                AuraPalette.primary,
                                AuraPalette.secondary.opacity(0.7)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: barWidth, height: height)
            }
        }
        .frame(height: columnHeight, alignment: .bottom)
    }
}

/// Day-of-week single-letter labels matching the bar columns.
/// `daysAgo[0]` is the leftmost letter (oldest in the row).
struct TrendLabelsRow: View {
    var calendar: Calendar = .current
    var today: Date = Date()
    var spacing: CGFloat = 8

    var body: some View {
        HStack(spacing: spacing) {
            ForEach(0..<7, id: \.self) { i in
                let date = calendar.date(byAdding: .day, value: -(6 - i), to: today) ?? today
                Text(letter(for: date))
                    .font(AuraType.monoMicro)
                    .foregroundStyle(AuraPalette.onSurfaceVariant)
                    .frame(width: 22)
            }
        }
        .accessibilityHidden(true)
    }

    private func letter(for date: Date) -> String {
        let weekday = calendar.component(.weekday, from: date)
        // Apple weekday: 1=Sun, 2=Mon... 7=Sat
        let letters = ["S", "M", "T", "W", "T", "F", "S"]
        return letters[(weekday - 1 + 7) % 7]
    }
}

#Preview("7-day bar chart") {
    VStack(spacing: 16) {
        SevenDayBarChart(counts: [1, 0, 2, 0, 1, 0, 1])
        TrendLabelsRow()

        SevenDayBarChart(counts: [0, 0, 0, 0, 0, 0, 0])
        TrendLabelsRow()

        SevenDayBarChart(counts: [3, 1, 2, 4, 2, 1, 5])
        TrendLabelsRow()
    }
    .padding()
    .background(AuraPalette.background)
}
