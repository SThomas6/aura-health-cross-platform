import Foundation
import HealthKit

/// Wraps `HKHealthStore` for the metrics Aura reads. iOS-side replacement
/// for the Android Health Connect integration.
///
/// Authorization is per-metric. We never write to HealthKit — read-only.
@MainActor
final class HealthKitService {
    static let shared = HealthKitService()

    private let store = HKHealthStore()

    /// HealthKit isn't available on iPad / Mac Catalyst out of the box.
    var isAvailable: Bool { HKHealthStore.isHealthDataAvailable() }

    // MARK: - Authorization

    /// Requests read access for every metric whose `HKObjectType` we know.
    /// `HealthMetric.bodyFat` etc. — if the system rejects an item we just
    /// silently get back "denied" status for it on subsequent reads.
    @discardableResult
    func requestAuthorization(for metrics: [HealthMetric]) async -> Bool {
        guard isAvailable else { return false }
        let toRead: Set<HKObjectType> = Set(metrics.compactMap(\.objectType))
        guard !toRead.isEmpty else { return false }
        do {
            try await store.requestAuthorization(toShare: [], read: toRead)
            return true
        } catch {
            return false
        }
    }

    /// Best-effort proxy for "do we have any chance of reading this metric?"
    /// Apple keeps the actual read-permission state private — `authorizationStatus`
    /// returns either "sharingDenied" / "sharingAuthorized" / "notDetermined",
    /// where "Authorized" really means "the user has been asked." A read can
    /// still return zero samples if the user denied or simply has no data.
    func authorizationStatus(for metric: HealthMetric) -> HKAuthorizationStatus {
        guard isAvailable, let type = metric.objectType else { return .notDetermined }
        return store.authorizationStatus(for: type)
    }

    // MARK: - Reads

    /// Returns the most recently relevant value for a metric, formatted as
    /// the user-facing display string (e.g. "7,842" / "62" / "6h 24m").
    /// Returns `nil` when no data is available or auth not yet granted.
    func latestValue(for metric: HealthMetric) async -> String? {
        guard isAvailable else { return nil }
        switch metric {
        case .steps:           return await dailyTotalSteps()
        case .heartRate:       return await averageHeartRateLast24h()
        case .sleep:           return await lastSleepDurationHours()
        case .weight:          return await latestQuantity(.bodyMass, unit: .gramUnit(with: .kilo), formatter: { String(format: "%.1f", $0) })
        case .bodyFat:         return await latestQuantity(.bodyFatPercentage, unit: .percent(), formatter: { String(format: "%.1f", $0 * 100) })
        case .respiratoryRate: return await latestQuantity(.respiratoryRate, unit: .count().unitDivided(by: .minute()), formatter: { String(format: "%.0f", $0) })
        case .bloodOxygen:     return await latestQuantity(.oxygenSaturation, unit: .percent(), formatter: { String(format: "%.0f", $0 * 100) })
        case .bloodPressure:   return nil   // Composite; out of scope for Phase 3.3
        }
    }

    /// 7-day daily series for sparkline charts. Aggregates per-day:
    /// steps → sum; heart rate / weight / others → daily average.
    func sevenDaySeries(for metric: HealthMetric) async -> [ChartPoint] {
        guard isAvailable, let qtType = metric.quantityType else { return [] }
        let now = Date()
        let cal = Calendar.current
        guard let start = cal.date(byAdding: .day, value: -6, to: cal.startOfDay(for: now)) else { return [] }

        let interval = DateComponents(day: 1)
        let predicate = HKQuery.predicateForSamples(withStart: start, end: now, options: .strictStartDate)

        let options: HKStatisticsOptions = (metric == .steps) ? .cumulativeSum : .discreteAverage

        return await withCheckedContinuation { continuation in
            let query = HKStatisticsCollectionQuery(
                quantityType: qtType,
                quantitySamplePredicate: predicate,
                options: options,
                anchorDate: cal.startOfDay(for: now),
                intervalComponents: interval
            )
            query.initialResultsHandler = { _, results, _ in
                guard let results else {
                    continuation.resume(returning: [])
                    return
                }
                var points: [ChartPoint] = []
                results.enumerateStatistics(from: start, to: now) { stats, _ in
                    let value: Double
                    if metric == .steps, let q = stats.sumQuantity() {
                        value = q.doubleValue(for: .count())
                    } else if let q = stats.averageQuantity(), let unit = metric.preferredUnit {
                        value = q.doubleValue(for: unit)
                    } else {
                        value = 0
                    }
                    points.append(ChartPoint(date: stats.startDate, value: value))
                }
                continuation.resume(returning: points)
            }
            store.execute(query)
        }
    }

    // MARK: - Internals

    private func dailyTotalSteps() async -> String? {
        guard let stepType = HKQuantityType.quantityType(forIdentifier: .stepCount) else { return nil }
        let cal = Calendar.current
        let start = cal.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(withStart: start, end: Date())
        let total: Double = await withCheckedContinuation { continuation in
            let query = HKStatisticsQuery(
                quantityType: stepType,
                quantitySamplePredicate: predicate,
                options: .cumulativeSum
            ) { _, stats, _ in
                let value = stats?.sumQuantity()?.doubleValue(for: .count()) ?? 0
                continuation.resume(returning: value)
            }
            store.execute(query)
        }
        guard total > 0 else { return nil }
        let f = NumberFormatter()
        f.numberStyle = .decimal
        return f.string(from: NSNumber(value: Int(total)))
    }

    private func averageHeartRateLast24h() async -> String? {
        guard let hrType = HKQuantityType.quantityType(forIdentifier: .heartRate) else { return nil }
        let now = Date()
        let start = Calendar.current.date(byAdding: .day, value: -1, to: now) ?? now
        let predicate = HKQuery.predicateForSamples(withStart: start, end: now)
        let avg: Double = await withCheckedContinuation { continuation in
            let query = HKStatisticsQuery(
                quantityType: hrType,
                quantitySamplePredicate: predicate,
                options: .discreteAverage
            ) { _, stats, _ in
                let bpmUnit = HKUnit.count().unitDivided(by: .minute())
                let value = stats?.averageQuantity()?.doubleValue(for: bpmUnit) ?? 0
                continuation.resume(returning: value)
            }
            store.execute(query)
        }
        guard avg > 0 else { return nil }
        return String(format: "%.0f", avg)
    }

    /// Returns "6h 24m"-style string for the most recent night's sleep.
    private func lastSleepDurationHours() async -> String? {
        guard let sleepType = HKCategoryType.categoryType(forIdentifier: .sleepAnalysis) else { return nil }
        let now = Date()
        let start = Calendar.current.date(byAdding: .day, value: -2, to: now) ?? now
        let predicate = HKQuery.predicateForSamples(withStart: start, end: now)
        let totalSeconds: TimeInterval = await withCheckedContinuation { continuation in
            let sort = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)
            let query = HKSampleQuery(
                sampleType: sleepType,
                predicate: predicate,
                limit: HKObjectQueryNoLimit,
                sortDescriptors: [sort]
            ) { _, samples, _ in
                let sleeping = (samples as? [HKCategorySample]) ?? []
                // Sum any "asleep" stage samples (Apple uses asleepCore/REM/Deep on iOS 16+).
                let asleepValues: Set<Int> = [
                    HKCategoryValueSleepAnalysis.asleepUnspecified.rawValue,
                    HKCategoryValueSleepAnalysis.asleepCore.rawValue,
                    HKCategoryValueSleepAnalysis.asleepDeep.rawValue,
                    HKCategoryValueSleepAnalysis.asleepREM.rawValue
                ]
                let total = sleeping
                    .filter { asleepValues.contains($0.value) }
                    .map { $0.endDate.timeIntervalSince($0.startDate) }
                    .reduce(0, +)
                continuation.resume(returning: total)
            }
            store.execute(query)
        }
        guard totalSeconds > 0 else { return nil }
        let hours = Int(totalSeconds / 3600)
        let minutes = Int((totalSeconds.truncatingRemainder(dividingBy: 3600)) / 60)
        return "\(hours)h \(minutes)m"
    }

    private func latestQuantity(_ id: HKQuantityTypeIdentifier,
                                 unit: HKUnit,
                                 formatter: @escaping (Double) -> String) async -> String? {
        guard let type = HKQuantityType.quantityType(forIdentifier: id) else { return nil }
        return await withCheckedContinuation { continuation in
            let sort = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)
            let query = HKSampleQuery(
                sampleType: type,
                predicate: nil,
                limit: 1,
                sortDescriptors: [sort]
            ) { _, samples, _ in
                guard let sample = samples?.first as? HKQuantitySample else {
                    continuation.resume(returning: nil)
                    return
                }
                continuation.resume(returning: formatter(sample.quantity.doubleValue(for: unit)))
            }
            store.execute(query)
        }
    }
}

// MARK: - HealthMetric ↔ HKObjectType mapping

extension HealthMetric {
    /// Used for authorization requests; nil for metrics we don't read yet.
    fileprivate var objectType: HKObjectType? {
        switch self {
        case .steps:           return HKQuantityType.quantityType(forIdentifier: .stepCount)
        case .heartRate:       return HKQuantityType.quantityType(forIdentifier: .heartRate)
        case .sleep:           return HKCategoryType.categoryType(forIdentifier: .sleepAnalysis)
        case .weight:          return HKQuantityType.quantityType(forIdentifier: .bodyMass)
        case .bodyFat:         return HKQuantityType.quantityType(forIdentifier: .bodyFatPercentage)
        case .respiratoryRate: return HKQuantityType.quantityType(forIdentifier: .respiratoryRate)
        case .bloodOxygen:     return HKQuantityType.quantityType(forIdentifier: .oxygenSaturation)
        case .bloodPressure:   return nil   // Composite; out of scope
        }
    }

    /// HKQuantityType for the metric, when applicable. Sleep is a category
    /// type so it's not exposed here.
    fileprivate var quantityType: HKQuantityType? {
        switch self {
        case .steps:           return HKQuantityType.quantityType(forIdentifier: .stepCount)
        case .heartRate:       return HKQuantityType.quantityType(forIdentifier: .heartRate)
        case .weight:          return HKQuantityType.quantityType(forIdentifier: .bodyMass)
        case .bodyFat:         return HKQuantityType.quantityType(forIdentifier: .bodyFatPercentage)
        case .respiratoryRate: return HKQuantityType.quantityType(forIdentifier: .respiratoryRate)
        case .bloodOxygen:     return HKQuantityType.quantityType(forIdentifier: .oxygenSaturation)
        case .sleep, .bloodPressure: return nil
        }
    }

    fileprivate var preferredUnit: HKUnit? {
        switch self {
        case .heartRate, .respiratoryRate: return HKUnit.count().unitDivided(by: .minute())
        case .weight: return HKUnit.gramUnit(with: .kilo)
        case .bodyFat, .bloodOxygen: return HKUnit.percent()
        case .steps: return HKUnit.count()
        case .sleep, .bloodPressure: return nil
        }
    }
}
