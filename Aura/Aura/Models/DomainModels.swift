import Foundation

// MARK: - Symptom Log

struct SymptomLog: Identifiable, Hashable {
    let id: UUID
    var symptomName: String
    var description: String
    var startAt: Date
    var endAt: Date?                      // nil = ongoing
    var severity: Int                     // 1–10
    var medication: String
    var contextTags: [String]
    var notes: String
    var createdAt: Date

    // Environmental snapshot (all optional)
    var locationName: String?
    var weatherDescription: String?
    var temperatureCelsius: Double?
    var humidityPercent: Int?
    var pressureHpa: Double?
    var airQualityIndex: Int?

    var photoIds: [UUID]
    var diagnosisId: UUID?                // linked doctor diagnosis if any

    var isOngoing: Bool { endAt == nil }
}

// MARK: - Medication

enum MedicationFrequency: Hashable {
    case daily
    case weekly(daysOfWeek: Set<Int>)     // 1 = Mon ... 7 = Sun (ISO)
    case oneOff(at: Date)
}

struct MedicationReminder: Identifiable, Hashable {
    let id: UUID
    var name: String
    var dosage: String
    var frequency: MedicationFrequency
    var timeOfDayMinutes: Int             // 0..1439, e.g. 480 = 8:00am
    var enabled: Bool
    var createdAt: Date

    var timeOfDay: DateComponents {
        DateComponents(hour: timeOfDayMinutes / 60, minute: timeOfDayMinutes % 60)
    }
}

enum DoseStatus: String, Hashable {
    case pending = "Pending"
    case taken = "Taken"
    case snoozed = "Snoozed"
    case missed = "Missed"
}

struct DoseEvent: Identifiable, Hashable {
    let id: UUID
    let medicationId: UUID
    let scheduledAt: Date
    var status: DoseStatus
    var actedAt: Date
}

// MARK: - Doctor

struct DoctorVisit: Identifiable, Hashable {
    let id: UUID
    var doctorName: String                // PII — never sent to AI
    var visitDate: Date
    var summary: String
    var coveredLogIds: Set<UUID>          // logs the doctor reviewed
    var diagnosisIds: [UUID]
    var createdAt: Date
}

struct DoctorDiagnosis: Identifiable, Hashable {
    let id: UUID
    let visitId: UUID
    var label: String                     // "Migraine" — sent to AI
    var notes: String                     // Prescription detail — not sent to AI
    var linkedLogIds: Set<UUID>
}

// MARK: - Health Conditions

struct HealthCondition: Identifiable, Hashable {
    let id: UUID
    var name: String
    var notes: String
    var createdAt: Date
}

// MARK: - Analysis

enum AnalysisGuidance: String, Hashable {
    case allClear = "All clear"
    case attention = "Needs attention"
}

struct AnalysisRun: Identifiable, Hashable {
    let id: UUID
    var completedAt: Date
    var guidance: AnalysisGuidance
    var headline: String
    var summaryMarkdown: String
    var includedLogIds: [UUID]
    var includedHealthMetrics: [String]
}

// MARK: - Reports

struct HealthReport: Identifiable, Hashable {
    let id: UUID
    var generatedAt: Date
    var totalLogCount: Int
    var averageSeverity: Double?
    var compressedBytes: Int
    var uncompressedBytes: Int
}

// MARK: - Health Metric

enum HealthMetric: String, CaseIterable, Identifiable, Hashable {
    case steps
    case heartRate
    case sleep
    case weight
    case bodyFat
    case respiratoryRate
    case bloodOxygen
    case bloodPressure

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .steps: return "Steps"
        case .heartRate: return "Heart Rate"
        case .sleep: return "Sleep"
        case .weight: return "Weight"
        case .bodyFat: return "Body Fat"
        case .respiratoryRate: return "Respiratory Rate"
        case .bloodOxygen: return "Blood Oxygen"
        case .bloodPressure: return "Blood Pressure"
        }
    }

    /// SF Symbol name for this metric.
    var symbolName: String {
        switch self {
        case .steps: return "figure.walk"
        case .heartRate: return "heart.fill"
        case .sleep: return "bed.double.fill"
        case .weight: return "scalemass.fill"
        case .bodyFat: return "person.fill"
        case .respiratoryRate: return "lungs.fill"
        case .bloodOxygen: return "drop.fill"
        case .bloodPressure: return "waveform.path.ecg"
        }
    }

    var unit: String {
        switch self {
        case .steps: return "steps"
        case .heartRate: return "bpm"
        case .sleep: return "hr"
        case .weight: return "kg"
        case .bodyFat: return "%"
        case .respiratoryRate: return "br/min"
        case .bloodOxygen: return "%"
        case .bloodPressure: return "mmHg"
        }
    }
}

struct HealthMetricSnapshot: Identifiable, Hashable {
    let id = UUID()
    let metric: HealthMetric
    let latestValue: String           // pre-formatted, e.g. "7,842" or "62"
    let trendDirection: TrendDirection
    let capturedAt: Date
}

enum TrendDirection: Hashable {
    case up, down, flat
}

// MARK: - User Profile

enum BiologicalSex: String, CaseIterable, Hashable {
    case female, male, intersex, preferNotToSay
    var displayName: String {
        switch self {
        case .female: return "Female"
        case .male: return "Male"
        case .intersex: return "Intersex"
        case .preferNotToSay: return "Prefer not to say"
        }
    }
}

struct UserProfile: Hashable {
    var displayName: String
    var dateOfBirth: Date?
    var biologicalSex: BiologicalSex?
}
