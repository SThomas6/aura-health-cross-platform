import SwiftUI

/// Bridges `HealthKitService` into SwiftUI as an `@Observable` store.
/// Falls back to `MockData.metricSnapshots` whenever real HealthKit data
/// is unavailable (simulator without enrolled samples, user denied
/// permission, or just no data yet) so the demo UI never looks empty.
@Observable
final class HealthMetricStore {
    /// Per-metric on/off state. Persisted to UserDefaults so the user's
    /// per-metric Health Data Settings choices survive relaunches.
    var enabledMetrics: Set<HealthMetric> {
        didSet { saveEnabled() }
    }

    /// Live snapshots used by `HomeView` and `HealthDataSettingsView`.
    private(set) var snapshots: [HealthMetricSnapshot] = []
    /// Per-metric 7-day sparkline data used on Home cards + Trends overlays.
    private(set) var sparklines: [HealthMetric: [ChartPoint]] = [:]
    private(set) var loaded = false
    private(set) var hasGrantedAnyPermission = false

    private let enabledKey = "aura.health.enabledMetrics.v1"
    @ObservationIgnored
    private let service = HealthKitService.shared

    init() {
        if let raw = UserDefaults.standard.array(forKey: enabledKey) as? [String] {
            self.enabledMetrics = Set(raw.compactMap(HealthMetric.init(rawValue:)))
        } else {
            self.enabledMetrics = [.steps, .heartRate, .sleep]
        }
    }

    /// Requests HealthKit auth for every currently-enabled metric, then
    /// pulls latest values + sparklines.
    func load() async {
        await requestAuthorizationForEnabled()
        await reload()
        loaded = true
    }

    /// Re-pulls latest values from HealthKit for every enabled metric.
    /// Falls back to `MockData` when HealthKit returns nothing.
    func reload() async {
        guard service.isAvailable else {
            snapshots = MockData.metricSnapshots
            sparklines = mockSparklines()
            return
        }
        var newSnapshots: [HealthMetricSnapshot] = []
        var newSparklines: [HealthMetric: [ChartPoint]] = [:]

        for metric in enabledMetrics.sorted(by: { $0.displayName < $1.displayName }) {
            let value = await service.latestValue(for: metric)
            let series = await service.sevenDaySeries(for: metric)

            if let value {
                newSnapshots.append(HealthMetricSnapshot(
                    metric: metric,
                    latestValue: value,
                    trendDirection: trend(for: series),
                    capturedAt: Date()
                ))
            }
            if !series.isEmpty {
                newSparklines[metric] = series
            }
        }

        if newSnapshots.isEmpty {
            // No real data — keep mocks visible for the demo.
            snapshots = MockData.metricSnapshots
            sparklines = mockSparklines()
            hasGrantedAnyPermission = false
        } else {
            snapshots = newSnapshots
            sparklines = newSparklines
            hasGrantedAnyPermission = true
        }
    }

    /// Public convenience for views that want a per-metric sparkline.
    func sparkline(for metric: HealthMetric) -> [ChartPoint] {
        sparklines[metric] ?? mockSparklineFor(metric)
    }

    /// Toggles a metric on. Requests authorization if granted moves us into
    /// new permission territory; otherwise just persists the toggle.
    func setEnabled(_ metric: HealthMetric, _ enabled: Bool) async {
        if enabled {
            enabledMetrics.insert(metric)
            _ = await service.requestAuthorization(for: [metric])
        } else {
            enabledMetrics.remove(metric)
        }
        await reload()
    }

    /// Called from `HealthDataSettingsView`'s "Connect" / "Disconnect" master
    /// toggle. Connecting requests auth for *all* enabled metrics in one
    /// system prompt; disconnecting just clears the cached snapshots locally
    /// (HealthKit's own privacy model handles real revocation in iOS Settings).
    func connect() async {
        _ = await service.requestAuthorization(for: Array(enabledMetrics))
        await reload()
    }

    func disconnect() {
        snapshots = []
        sparklines = [:]
        hasGrantedAnyPermission = false
    }

    // MARK: - Internals

    private func requestAuthorizationForEnabled() async {
        guard !enabledMetrics.isEmpty else { return }
        _ = await service.requestAuthorization(for: Array(enabledMetrics))
    }

    private func saveEnabled() {
        UserDefaults.standard.set(enabledMetrics.map(\.rawValue),
                                  forKey: enabledKey)
    }

    /// 7-day points → simple up/down/flat heuristic.
    private func trend(for points: [ChartPoint]) -> TrendDirection {
        guard points.count >= 2 else { return .flat }
        let firstHalf = points.prefix(points.count / 2).map(\.value).reduce(0, +)
        let secondHalf = points.suffix(points.count / 2).map(\.value).reduce(0, +)
        let delta = secondHalf - firstHalf
        let pivot = max(abs(firstHalf), 1) * 0.05
        if delta > pivot { return .up }
        if delta < -pivot { return .down }
        return .flat
    }

    private func mockSparklines() -> [HealthMetric: [ChartPoint]] {
        [
            .steps: MockData.stepsSparkline,
            .heartRate: MockData.heartRateSparkline,
            .sleep: MockData.sleepSparkline
        ]
    }

    private func mockSparklineFor(_ metric: HealthMetric) -> [ChartPoint] {
        switch metric {
        case .steps:     return MockData.stepsSparkline
        case .heartRate: return MockData.heartRateSparkline
        case .sleep:     return MockData.sleepSparkline
        default:         return MockData.stepsSparkline
        }
    }
}
