package com.aurahealth.shared.repo

import com.aurahealth.shared.db.AuraDatabase
import com.aurahealth.shared.db.DatabaseDriverFactory

/// Composition root for the shared module. iOS calls this once at launch
/// from `AuraApp.swift`; Android does the same from `AuraApplication.kt`.
class AppContainer(driverFactory: DatabaseDriverFactory) {
    private val database: AuraDatabase = AuraDatabase(driverFactory.createDriver())

    val symptomLogRepository: SymptomLogRepository by lazy { SymptomLogRepository(database) }
    val medicationRepository: MedicationRepository by lazy { MedicationRepository(database) }
    val doctorVisitRepository: DoctorVisitRepository by lazy { DoctorVisitRepository(database) }
    val analysisRepository: AnalysisRepository by lazy { AnalysisRepository(database) }
    val healthConditionRepository: HealthConditionRepository by lazy { HealthConditionRepository(database) }
    val reportRepository: ReportRepository by lazy { ReportRepository(database) }
}
