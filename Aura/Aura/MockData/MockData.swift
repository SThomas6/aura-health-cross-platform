import Foundation

/// In-memory fixtures so screens are demoable before KMP/persistence wiring.
enum MockData {
    static let now = Date()
    private static let cal = Calendar.current

    private static func daysAgo(_ days: Int, hour: Int = 9, minute: Int = 0) -> Date {
        let base = cal.date(byAdding: .day, value: -days, to: now) ?? now
        return cal.date(bySettingHour: hour, minute: minute, second: 0, of: base) ?? base
    }

    // MARK: Symptom logs

    static let symptomLogs: [SymptomLog] = [
        SymptomLog(
            id: UUID(),
            symptomName: "Migraine",
            description: "Throbbing pain behind the right eye, sensitivity to light.",
            startAt: daysAgo(0, hour: 7, minute: 30),
            endAt: nil,
            severity: 7,
            medication: "Ibuprofen 400mg",
            contextTags: ["Poor sleep", "Stress"],
            notes: "Started after a late night. Lying down helps.",
            createdAt: daysAgo(0, hour: 7, minute: 45),
            locationName: "London, UK",
            weatherDescription: "Overcast",
            temperatureCelsius: 11.2,
            humidityPercent: 78,
            pressureHpa: 1003.4,
            airQualityIndex: 42,
            photoIds: [],
            diagnosisId: nil
        ),
        SymptomLog(
            id: UUID(),
            symptomName: "Joint pain",
            description: "Stiffness in left knee.",
            startAt: daysAgo(1, hour: 18, minute: 15),
            endAt: daysAgo(1, hour: 22, minute: 0),
            severity: 4,
            medication: "None",
            contextTags: ["Exercise"],
            notes: "After a long walk.",
            createdAt: daysAgo(1, hour: 22, minute: 5),
            locationName: "London, UK",
            weatherDescription: "Light rain",
            temperatureCelsius: 9.0,
            humidityPercent: 88,
            pressureHpa: 998.2,
            airQualityIndex: 35,
            photoIds: [],
            diagnosisId: nil
        ),
        SymptomLog(
            id: UUID(),
            symptomName: "Fatigue",
            description: "Heavy tiredness through the afternoon.",
            startAt: daysAgo(3, hour: 14, minute: 0),
            endAt: daysAgo(3, hour: 19, minute: 30),
            severity: 5,
            medication: "None",
            contextTags: ["Skipped meal", "Poor sleep"],
            notes: "Couldn't focus at work.",
            createdAt: daysAgo(3, hour: 19, minute: 35),
            locationName: nil,
            weatherDescription: "Sunny",
            temperatureCelsius: 14.5,
            humidityPercent: 60,
            pressureHpa: 1015.0,
            airQualityIndex: 28,
            photoIds: [],
            diagnosisId: nil
        ),
        SymptomLog(
            id: UUID(),
            symptomName: "Headache",
            description: "Tension headache across forehead.",
            startAt: daysAgo(6, hour: 16, minute: 0),
            endAt: daysAgo(6, hour: 20, minute: 0),
            severity: 3,
            medication: "Paracetamol 500mg",
            contextTags: ["Screen time"],
            notes: "Better after a break from the laptop.",
            createdAt: daysAgo(6, hour: 20, minute: 5),
            locationName: "London, UK",
            weatherDescription: "Clear",
            temperatureCelsius: 12.0,
            humidityPercent: 65,
            pressureHpa: 1018.0,
            airQualityIndex: 31,
            photoIds: [],
            diagnosisId: nil
        ),
        SymptomLog(
            id: UUID(),
            symptomName: "Nausea",
            description: "Mild nausea after lunch.",
            startAt: daysAgo(9, hour: 13, minute: 30),
            endAt: daysAgo(9, hour: 15, minute: 0),
            severity: 2,
            medication: "None",
            contextTags: [],
            notes: "",
            createdAt: daysAgo(9, hour: 15, minute: 5),
            locationName: nil,
            weatherDescription: nil,
            temperatureCelsius: nil,
            humidityPercent: nil,
            pressureHpa: nil,
            airQualityIndex: nil,
            photoIds: [],
            diagnosisId: nil
        )
    ]

    // MARK: Medication

    static let medications: [MedicationReminder] = [
        MedicationReminder(
            id: UUID(),
            name: "Ibuprofen",
            dosage: "200mg, 1 tablet",
            frequency: .daily,
            timeOfDayMinutes: 8 * 60,
            enabled: true,
            createdAt: daysAgo(30)
        ),
        MedicationReminder(
            id: UUID(),
            name: "Vitamin D",
            dosage: "1000 IU",
            frequency: .daily,
            timeOfDayMinutes: 9 * 60,
            enabled: true,
            createdAt: daysAgo(60)
        ),
        MedicationReminder(
            id: UUID(),
            name: "Antihistamine",
            dosage: "10mg",
            frequency: .weekly(daysOfWeek: [1, 3, 5]),
            timeOfDayMinutes: 21 * 60,
            enabled: false,
            createdAt: daysAgo(90)
        )
    ]

    // MARK: Doctor visits

    static let doctorVisits: [DoctorVisit] = [
        DoctorVisit(
            id: UUID(),
            doctorName: "Dr. Aisha Patel",
            visitDate: daysAgo(14),
            summary: "Discussed recurring migraines. Recommended sleep hygiene changes and a follow-up in 6 weeks if no improvement.",
            coveredLogIds: [],
            diagnosisIds: [],
            createdAt: daysAgo(14)
        )
    ]

    static let diagnoses: [DoctorDiagnosis] = []

    // MARK: Health conditions

    static let healthConditions: [HealthCondition] = [
        HealthCondition(
            id: UUID(),
            name: "Mild asthma",
            notes: "Diagnosed 2018. Inhaler as needed.",
            createdAt: daysAgo(365)
        )
    ]

    // MARK: Analysis runs

    static let analysisRuns: [AnalysisRun] = [
        AnalysisRun(
            id: UUID(),
            completedAt: daysAgo(0, hour: 8, minute: 15),
            guidance: .attention,
            headline: "Recurring migraines may correlate with poor sleep",
            summaryMarkdown: """
            ## Summary

            Across the last 14 days, **3 of your 5 symptom episodes** are migraines or tension headaches. The pattern shows:

            - Episodes consistently follow nights with **less than 6 hours of sleep** (per Health data).
            - Severity is higher on days with **lower barometric pressure**.
            - Stress tags appear on every migraine entry.

            ## Suggested next steps

            1. Track sleep duration alongside symptoms for two more weeks.
            2. Consider discussing the pressure-sensitivity pattern with your GP at your next visit.
            3. Continue logging context tags — they're producing useful signal.

            *This is informational only and does not replace medical advice.*
            """,
            includedLogIds: symptomLogs.map(\.id),
            includedHealthMetrics: ["sleep", "heart_rate"]
        ),
        AnalysisRun(
            id: UUID(),
            completedAt: daysAgo(7, hour: 9, minute: 30),
            guidance: .allClear,
            headline: "Symptoms have eased over the past week",
            summaryMarkdown: """
            ## Summary

            Your symptom severity has trended **downward** over the last 7 days. No new episodes in the past 3 days.

            Keep doing what you're doing.
            """,
            includedLogIds: [],
            includedHealthMetrics: ["steps", "sleep"]
        )
    ]

    // MARK: Reports

    static let reports: [HealthReport] = [
        HealthReport(
            id: UUID(),
            generatedAt: daysAgo(2),
            totalLogCount: 12,
            averageSeverity: 4.3,
            compressedBytes: 84_320,
            uncompressedBytes: 312_400
        )
    ]

    // MARK: Health metrics

    static let metricSnapshots: [HealthMetricSnapshot] = [
        HealthMetricSnapshot(metric: .steps, latestValue: "7,842", trendDirection: .up, capturedAt: now),
        HealthMetricSnapshot(metric: .heartRate, latestValue: "62", trendDirection: .flat, capturedAt: now),
        HealthMetricSnapshot(metric: .sleep, latestValue: "6h 24m", trendDirection: .down, capturedAt: now)
    ]

    // MARK: User profile

    static let userProfile = UserProfile(
        displayName: "Steffan",
        dateOfBirth: cal.date(from: DateComponents(year: 2002, month: 6, day: 12)),
        biologicalSex: .male
    )

    // MARK: Chart fixtures (used by Phase 1B chart previews + Home Insights)

    /// Last 7 days of entry counts (for SevenDayBarChart on Home Insights).
    static var sevenDayCounts: [Int] {
        // Newest last; first index = 6 days ago.
        [1, 0, 2, 0, 1, 0, 1]
    }

    /// 7-day step count series for sparkline preview.
    static var stepsSparkline: [ChartPoint] {
        sparklineSeries(values: [6234, 7102, 5984, 8203, 7842, 4501, 7842])
    }

    /// 7-day heart rate average series.
    static var heartRateSparkline: [ChartPoint] {
        sparklineSeries(values: [64, 62, 63, 65, 61, 60, 62])
    }

    /// 7-day sleep hours series.
    static var sleepSparkline: [ChartPoint] {
        sparklineSeries(values: [7.2, 6.8, 7.0, 5.9, 6.4, 6.1, 6.4])
    }

    /// 14-day severity trend series for Trends preview chart on Home.
    static var severityTrendSeries: ChartSeries {
        let dates = (0..<14).reversed().map { daysAgo($0) }
        let values: [Double] = [3, 0, 4, 0, 0, 5, 7, 0, 0, 4, 0, 6, 0, 7]
        let points = zip(dates, values).map { ChartPoint(date: $0, value: $1) }
        return ChartSeries(
            name: "Severity",
            unit: nil,
            kind: .symptom,
            color: AuraSeverity.color(for: 6),
            points: points
        )
    }

    /// Optional environmental overlay (humidity %).
    static var humidityOverlay: ChartSeries {
        let dates = (0..<14).reversed().map { daysAgo($0) }
        let values: [Double] = [60, 62, 71, 78, 80, 75, 82, 88, 85, 70, 65, 72, 80, 78]
        let points = zip(dates, values).map { ChartPoint(date: $0, value: $1) }
        return ChartSeries(
            name: "Humidity",
            unit: "%",
            kind: .environmental,
            color: AuraPalette.tertiary,
            points: points
        )
    }

    /// Optional Health metric overlay (sleep hours).
    static var sleepOverlay: ChartSeries {
        let dates = (0..<14).reversed().map { daysAgo($0) }
        let values: [Double] = [7.2, 6.8, 7.0, 5.9, 6.4, 6.1, 6.4, 5.5, 5.2, 6.8, 7.1, 6.0, 5.3, 5.8]
        let points = zip(dates, values).map { ChartPoint(date: $0, value: $1) }
        return ChartSeries(
            name: "Sleep",
            unit: "h",
            kind: .health,
            color: AuraPalette.primary,
            points: points
        )
    }

    private static func sparklineSeries(values: [Double]) -> [ChartPoint] {
        let dates = (0..<values.count).reversed().map { daysAgo($0) }
        return zip(dates, values).map { ChartPoint(date: $0, value: $1) }
    }
}

private extension MockData {
    static func sparklineSeries(values: [Int]) -> [ChartPoint] {
        sparklineSeries(values: values.map(Double.init))
    }
}
