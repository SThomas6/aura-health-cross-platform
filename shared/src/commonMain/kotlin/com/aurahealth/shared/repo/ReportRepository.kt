package com.aurahealth.shared.repo

import app.cash.sqldelight.coroutines.asFlow
import app.cash.sqldelight.coroutines.mapToList
import com.aurahealth.shared.db.AuraDatabase
import com.aurahealth.shared.domain.HealthReport
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.map
import kotlinx.datetime.Instant

class ReportRepository(private val db: AuraDatabase) {

    fun all(): Flow<List<HealthReport>> =
        db.reportsQueries.selectAll().asFlow()
            .mapToList(Dispatchers.Default)
            .map { rows ->
                rows.map { r ->
                    HealthReport(
                        id = r.id,
                        generatedAt = Instant.fromEpochMilliseconds(r.generated_at_epoch_millis),
                        totalLogCount = r.total_log_count.toInt(),
                        averageSeverity = r.average_severity,
                        compressedBytes = r.compressed_bytes,
                        uncompressedBytes = r.uncompressed_bytes
                    )
                }
            }

    fun upsert(report: HealthReport, fileName: String) {
        db.reportsQueries.upsert(
            id = report.id,
            compressed_file_name = fileName,
            generated_at_epoch_millis = report.generatedAt.toEpochMilliseconds(),
            uncompressed_bytes = report.uncompressedBytes,
            compressed_bytes = report.compressedBytes,
            total_log_count = report.totalLogCount.toLong(),
            average_severity = report.averageSeverity
        )
    }

    fun delete(id: String) {
        db.reportsQueries.deleteById(id)
    }
}
