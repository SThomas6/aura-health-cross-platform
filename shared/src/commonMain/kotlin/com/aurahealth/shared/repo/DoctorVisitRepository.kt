package com.aurahealth.shared.repo

import app.cash.sqldelight.coroutines.asFlow
import app.cash.sqldelight.coroutines.mapToList
import com.aurahealth.shared.db.AuraDatabase
import com.aurahealth.shared.domain.DoctorDiagnosis
import com.aurahealth.shared.domain.DoctorVisit
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.map
import kotlinx.datetime.Instant

class DoctorVisitRepository(private val db: AuraDatabase) {

    fun allVisitsOnce(): List<DoctorVisit> =
        db.doctorVisitsQueries.selectAllVisits().executeAsList().map { r ->
            DoctorVisit(
                id = r.id,
                doctorName = r.doctor_name,
                visitDate = Instant.fromEpochMilliseconds(r.visit_date_epoch_millis),
                summary = r.summary,
                coveredLogIds = db.doctorVisitsQueries.selectCoveredLogIdsForVisit(r.id).executeAsList().toSet(),
                diagnosisIds = db.doctorVisitsQueries.selectDiagnosesForVisit(r.id).executeAsList().map { it.id },
                createdAt = Instant.fromEpochMilliseconds(r.created_at_epoch_millis)
            )
        }

    fun visits(): Flow<List<DoctorVisit>> =
        db.doctorVisitsQueries.selectAllVisits().asFlow()
            .mapToList(Dispatchers.Default)
            .map { rows ->
                rows.map { r ->
                    val coveredIds = db.doctorVisitsQueries.selectCoveredLogIdsForVisit(r.id).executeAsList().toSet()
                    val diagnosisIds = db.doctorVisitsQueries.selectDiagnosesForVisit(r.id).executeAsList().map { it.id }
                    DoctorVisit(
                        id = r.id,
                        doctorName = r.doctor_name,
                        visitDate = Instant.fromEpochMilliseconds(r.visit_date_epoch_millis),
                        summary = r.summary,
                        coveredLogIds = coveredIds,
                        diagnosisIds = diagnosisIds,
                        createdAt = Instant.fromEpochMilliseconds(r.created_at_epoch_millis)
                    )
                }
            }

    /// Upserts the visit + its diagnoses + reconciles covered-log links and
    /// linked-log links per diagnosis. Run inside a transaction so a partial
    /// failure leaves the prior state intact.
    fun upsert(visit: DoctorVisit, diagnoses: List<DoctorDiagnosis>) {
        db.transaction {
            db.doctorVisitsQueries.upsertVisit(
                id = visit.id,
                doctor_name = visit.doctorName,
                visit_date_epoch_millis = visit.visitDate.toEpochMilliseconds(),
                summary = visit.summary,
                created_at_epoch_millis = visit.createdAt.toEpochMilliseconds()
            )
            // Reset covered-log links to match the new set.
            db.doctorVisitsQueries.selectCoveredLogIdsForVisit(visit.id).executeAsList().forEach {
                db.doctorVisitsQueries.removeCoveredLog(visit.id, it)
            }
            visit.coveredLogIds.forEach { logId ->
                db.doctorVisitsQueries.addCoveredLog(visit.id, logId)
            }

            // Reconcile diagnoses: delete any prior diagnosis for this visit
            // not in the new list, then upsert the new set.
            val keepIds = diagnoses.map { it.id }.toSet()
            db.doctorVisitsQueries.selectDiagnosesForVisit(visit.id).executeAsList()
                .filter { it.id !in keepIds }
                .forEach { db.doctorVisitsQueries.deleteDiagnosis(it.id) }

            for (d in diagnoses) {
                db.doctorVisitsQueries.upsertDiagnosis(
                    id = d.id,
                    visit_id = visit.id,
                    label = d.label,
                    notes = d.notes,
                    created_at_epoch_millis = visit.createdAt.toEpochMilliseconds()
                )
                db.doctorVisitsQueries.selectLinkedLogIdsForDiagnosis(d.id).executeAsList().forEach {
                    db.doctorVisitsQueries.removeLinkedLog(d.id, it)
                }
                d.linkedLogIds.forEach { logId ->
                    db.doctorVisitsQueries.addLinkedLog(d.id, logId)
                }
            }
        }
    }

    fun delete(id: String) {
        db.doctorVisitsQueries.deleteVisit(id)
    }

    fun diagnoses(visitId: String): List<DoctorDiagnosis> =
        db.doctorVisitsQueries.selectDiagnosesForVisit(visitId).executeAsList().map { d ->
            DoctorDiagnosis(
                id = d.id,
                visitId = d.visit_id,
                label = d.label,
                notes = d.notes,
                linkedLogIds = db.doctorVisitsQueries
                    .selectLinkedLogIdsForDiagnosis(d.id)
                    .executeAsList()
                    .toSet()
            )
        }
}
