import SwiftUI

/// A single time-series point. Used by sparklines, line charts, bar charts.
struct ChartPoint: Hashable, Identifiable {
    let id = UUID()
    let date: Date
    let value: Double
}

/// Categorises a chart series for legend pills + color theming.
enum ChartSeriesKind: Hashable {
    case symptom        // pink/severity colored
    case environmental  // tertiary
    case health         // primary

    var assistLabel: String {
        switch self {
        case .symptom: return "SYMPTOM"
        case .environmental: return "ENV"
        case .health: return "HEALTH"
        }
    }

    var assistColor: Color {
        switch self {
        case .symptom: return AuraSeverity.color(for: 5)
        case .environmental: return AuraPalette.tertiary
        case .health: return AuraPalette.primary
        }
    }
}

/// A series rendered on multi-series charts (Trends, etc.) and described in
/// the LegendCard.
struct ChartSeries: Identifiable, Hashable {
    let id = UUID()
    let name: String        // "Severity", "Humidity", "Heart rate"
    let unit: String?       // "%", "bpm", nil
    let kind: ChartSeriesKind
    let color: Color
    let points: [ChartPoint]

    var minValue: Double { points.map(\.value).min() ?? 0 }
    var maxValue: Double { points.map(\.value).max() ?? 0 }
    var rangeText: String {
        guard !points.isEmpty else { return "—" }
        let lo = minValue, hi = maxValue
        if let unit { return "\(formatted(lo)) – \(formatted(hi)) \(unit)" }
        return "\(formatted(lo)) – \(formatted(hi))"
    }

    private func formatted(_ v: Double) -> String {
        if v == floor(v) { return String(Int(v)) }
        return String(format: "%.1f", v)
    }
}

/// What axis labels to format under a chart.
enum ChartTimeRange: Hashable {
    case day        // hour-of-day labels
    case week       // weekday letters
    case month      // dates
    case sixMonths  // months
    case year       // months

    var assistTitle: String {
        switch self {
        case .day: "Day"
        case .week: "Week"
        case .month: "Month"
        case .sixMonths: "6m"
        case .year: "Year"
        }
    }
}
