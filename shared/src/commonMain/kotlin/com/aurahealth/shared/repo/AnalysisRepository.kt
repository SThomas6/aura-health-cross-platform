package com.aurahealth.shared.repo

import app.cash.sqldelight.coroutines.asFlow
import app.cash.sqldelight.coroutines.mapToList
import com.aurahealth.shared.db.AuraDatabase
import com.aurahealth.shared.domain.AnalysisGuidance
import com.aurahealth.shared.domain.AnalysisRun
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.map
import kotlinx.datetime.Instant

class AnalysisRepository(private val db: AuraDatabase) {

    fun allOnce(): List<AnalysisRun> =
        db.analysisRunsQueries.selectAll().executeAsList().map(::rowToDomain)

    fun runs(): Flow<List<AnalysisRun>> =
        db.analysisRunsQueries.selectAll().asFlow()
            .mapToList(Dispatchers.Default)
            .map { rows -> rows.map(::rowToDomain) }

    private fun rowToDomain(r: com.aurahealth.shared.db.Analysis_runs): AnalysisRun =
        AnalysisRun(
            id = r.id,
            completedAt = Instant.fromEpochMilliseconds(r.completed_at_epoch_millis),
            guidance = decodeGuidance(r.guidance_name),
            headline = r.headline,
            summaryMarkdown = r.summary_text,
            includedLogIds = db.analysisRunsQueries.selectLogIdsForRun(r.id).executeAsList(),
            includedHealthMetrics = r.health_metrics_csv?.takeIf { it.isNotBlank() }?.split(",") ?: emptyList()
        )

    fun upsert(run: AnalysisRun) {
        db.transaction {
            db.analysisRunsQueries.upsertRun(
                id = run.id,
                completed_at_epoch_millis = run.completedAt.toEpochMilliseconds(),
                guidance_name = encodeGuidance(run.guidance),
                headline = run.headline,
                summary_text = run.summaryMarkdown,
                health_metrics_csv = run.includedHealthMetrics.joinToString(",")
            )
            // Replace prior log links — the FK has ON DELETE CASCADE only for
            // the run row, not for individual link updates.
            db.analysisRunsQueries.selectLogIdsForRun(run.id).executeAsList().forEach {
                db.analysisRunsQueries.removeRunLog(run.id, it)
            }
            run.includedLogIds.forEach { logId ->
                db.analysisRunsQueries.addRunLog(run.id, logId)
            }
        }
    }

    private fun encodeGuidance(g: AnalysisGuidance): String = when (g) {
        AnalysisGuidance.AllClear -> "ALL_CLEAR"
        AnalysisGuidance.Attention -> "ATTENTION"
    }

    private fun decodeGuidance(name: String): AnalysisGuidance = when (name) {
        "ATTENTION" -> AnalysisGuidance.Attention
        "ALL_CLEAR" -> AnalysisGuidance.AllClear
        else -> error("Unknown guidance value '$name' in analysis_runs.guidance_name")
    }

    fun delete(id: String) {
        db.analysisRunsQueries.deleteRun(id)
    }
}
