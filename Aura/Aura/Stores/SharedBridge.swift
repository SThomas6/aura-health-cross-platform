import Foundation
import AuraShared

/// Bridges Kotlin domain types from `AuraShared` (KMP) to the Swift domain
/// structs the SwiftUI views expect.
///
/// Kotlin types are exposed in Swift with their `swift_name` strip — many
/// collide with our own Swift `SymptomLog`, `AppContainer` etc. We
/// disambiguate via module qualification (`AuraShared.X`).

// MARK: - Container singleton

enum Shared {
    static let container: AuraShared.AppContainer = {
        AuraShared.AppContainer(driverFactory: AuraShared.DatabaseDriverFactory())
    }()
}

// MARK: - Date <-> Instant

extension Date {
    init(kotlinInstant: AuraShared.Instant) {
        self = Date(timeIntervalSince1970: TimeInterval(kotlinInstant.toEpochMilliseconds()) / 1000.0)
    }
    var asKotlinInstant: AuraShared.Instant {
        AuraShared.Instant.Companion.shared.fromEpochMilliseconds(
            epochMilliseconds: Int64(self.timeIntervalSince1970 * 1000)
        )
    }
}

// MARK: - Helpers

private func uuid(from string: String) -> UUID {
    UUID(uuidString: string) ?? UUID()
}

// MARK: - SymptomLog

extension SymptomLog {
    init(shared: AuraShared.SymptomLog) {
        self.init(
            id: uuid(from: shared.id),
            symptomName: shared.symptomName,
            description: shared.description_,
            startAt: Date(kotlinInstant: shared.startAt),
            endAt: shared.endAt.map { Date(kotlinInstant: $0) },
            severity: Int(shared.severity),
            medication: shared.medication,
            contextTags: shared.contextTags,
            notes: shared.notes,
            createdAt: Date(kotlinInstant: shared.createdAt),
            locationName: shared.locationName,
            weatherDescription: shared.weatherDescription,
            temperatureCelsius: shared.temperatureCelsius?.doubleValue,
            humidityPercent: shared.humidityPercent?.intValue,
            pressureHpa: shared.pressureHpa?.doubleValue,
            airQualityIndex: shared.airQualityIndex?.intValue,
            photoIds: shared.photoIds.compactMap { UUID(uuidString: $0) },
            diagnosisId: shared.diagnosisId.flatMap { UUID(uuidString: $0) }
        )
    }

    var asShared: AuraShared.SymptomLog {
        AuraShared.SymptomLog(
            id: id.uuidString,
            symptomName: symptomName,
            description: description,
            startAt: startAt.asKotlinInstant,
            endAt: endAt?.asKotlinInstant,
            severity: Int32(severity),
            medication: medication,
            contextTags: contextTags,
            notes: notes,
            createdAt: createdAt.asKotlinInstant,
            locationName: locationName,
            weatherDescription: weatherDescription,
            temperatureCelsius: temperatureCelsius.map { KotlinDouble(double: $0) },
            humidityPercent: humidityPercent.map { KotlinInt(int: Int32($0)) },
            pressureHpa: pressureHpa.map { KotlinDouble(double: $0) },
            airQualityIndex: airQualityIndex.map { KotlinInt(int: Int32($0)) },
            photoIds: photoIds.map(\.uuidString),
            diagnosisId: diagnosisId?.uuidString
        )
    }
}

// MARK: - MedicationFrequency

extension MedicationFrequency {
    init(shared: AuraShared.MedicationFrequency) {
        if shared is AuraShared.MedicationFrequencyDaily {
            self = .daily
        } else if let weekly = shared as? AuraShared.MedicationFrequencyWeekly {
            let days = Array(weekly.daysOfWeek).map { Int($0.int32Value) }
            self = .weekly(daysOfWeek: Set(days))
        } else if let oneOff = shared as? AuraShared.MedicationFrequencyOneOff {
            self = .oneOff(at: Date(kotlinInstant: oneOff.at))
        } else {
            self = .daily
        }
    }

    var asShared: AuraShared.MedicationFrequency {
        switch self {
        case .daily:
            return AuraShared.MedicationFrequencyDaily.shared
        case .weekly(let days):
            // Pass a Swift Set<KotlinInt> directly. The previous
            // `NSSet(array:) as! Set<KotlinInt>` would trap because NSSet
            // bridges to `Set<AnyHashable>`, not `Set<KotlinInt>`.
            let kotlinDays: Set<KotlinInt> = Set(days.map { KotlinInt(int: Int32($0)) })
            return AuraShared.MedicationFrequencyWeekly(daysOfWeek: kotlinDays)
        case .oneOff(let date):
            return AuraShared.MedicationFrequencyOneOff(at: date.asKotlinInstant)
        }
    }
}

// MARK: - MedicationReminder

extension MedicationReminder {
    init(shared: AuraShared.MedicationReminder) {
        self.init(
            id: uuid(from: shared.id),
            name: shared.name,
            dosage: shared.dosage,
            frequency: MedicationFrequency(shared: shared.frequency),
            timeOfDayMinutes: Int(shared.timeOfDayMinutes),
            enabled: shared.enabled,
            createdAt: Date(kotlinInstant: shared.createdAt)
        )
    }

    var asShared: AuraShared.MedicationReminder {
        AuraShared.MedicationReminder(
            id: id.uuidString,
            name: name,
            dosage: dosage,
            frequency: frequency.asShared,
            timeOfDayMinutes: Int32(timeOfDayMinutes),
            enabled: enabled,
            createdAt: createdAt.asKotlinInstant
        )
    }
}

// MARK: - DoctorVisit

extension DoctorVisit {
    init(shared: AuraShared.DoctorVisit) {
        let coveredIds = Array(shared.coveredLogIds).compactMap { UUID(uuidString: $0) }
        let diagnosisIds = shared.diagnosisIds.compactMap { UUID(uuidString: $0) }
        self.init(
            id: uuid(from: shared.id),
            doctorName: shared.doctorName,
            visitDate: Date(kotlinInstant: shared.visitDate),
            summary: shared.summary,
            coveredLogIds: Set(coveredIds),
            diagnosisIds: diagnosisIds,
            createdAt: Date(kotlinInstant: shared.createdAt)
        )
    }

    var asShared: AuraShared.DoctorVisit {
        // Pass a Swift Set<String> directly — the previous `NSSet(...) as!
        // Set<String>` would trap on first call.
        AuraShared.DoctorVisit(
            id: id.uuidString,
            doctorName: doctorName,
            visitDate: visitDate.asKotlinInstant,
            summary: summary,
            coveredLogIds: Set(coveredLogIds.map(\.uuidString)),
            diagnosisIds: diagnosisIds.map(\.uuidString),
            createdAt: createdAt.asKotlinInstant
        )
    }
}

// MARK: - DoctorDiagnosis

extension DoctorDiagnosis {
    init(shared: AuraShared.DoctorDiagnosis) {
        self.init(
            id: uuid(from: shared.id),
            visitId: uuid(from: shared.visitId),
            label: shared.label,
            notes: shared.notes,
            linkedLogIds: Set(Array(shared.linkedLogIds).compactMap { UUID(uuidString: $0) })
        )
    }

    var asShared: AuraShared.DoctorDiagnosis {
        AuraShared.DoctorDiagnosis(
            id: id.uuidString,
            visitId: visitId.uuidString,
            label: label,
            notes: notes,
            linkedLogIds: Set(linkedLogIds.map(\.uuidString))
        )
    }
}

// MARK: - AnalysisGuidance + AnalysisRun

extension AnalysisGuidance {
    init(shared: AuraShared.AnalysisGuidance) {
        if shared == AuraShared.AnalysisGuidance.attention {
            self = .attention
        } else {
            self = .allClear
        }
    }

    var asShared: AuraShared.AnalysisGuidance {
        switch self {
        case .allClear:  return AuraShared.AnalysisGuidance.allclear
        case .attention: return AuraShared.AnalysisGuidance.attention
        }
    }
}

extension AnalysisRun {
    init(shared: AuraShared.AnalysisRun) {
        self.init(
            id: uuid(from: shared.id),
            completedAt: Date(kotlinInstant: shared.completedAt),
            guidance: AnalysisGuidance(shared: shared.guidance),
            headline: shared.headline,
            summaryMarkdown: shared.summaryMarkdown,
            includedLogIds: shared.includedLogIds.compactMap { UUID(uuidString: $0) },
            includedHealthMetrics: shared.includedHealthMetrics
        )
    }

    var asShared: AuraShared.AnalysisRun {
        AuraShared.AnalysisRun(
            id: id.uuidString,
            completedAt: completedAt.asKotlinInstant,
            guidance: guidance.asShared,
            headline: headline,
            summaryMarkdown: summaryMarkdown,
            includedLogIds: includedLogIds.map(\.uuidString),
            includedHealthMetrics: includedHealthMetrics
        )
    }
}

// MARK: - HealthCondition

extension HealthCondition {
    init(shared: AuraShared.HealthCondition) {
        self.init(
            id: uuid(from: shared.id),
            name: shared.name,
            notes: shared.notes,
            createdAt: Date(kotlinInstant: shared.createdAt)
        )
    }

    var asShared: AuraShared.HealthCondition {
        AuraShared.HealthCondition(
            id: id.uuidString,
            name: name,
            notes: notes,
            createdAt: createdAt.asKotlinInstant
        )
    }
}
