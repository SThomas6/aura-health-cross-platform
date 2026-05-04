package com.aurahealth.shared.repo

import app.cash.sqldelight.coroutines.asFlow
import app.cash.sqldelight.coroutines.mapToList
import com.aurahealth.shared.db.AuraDatabase
import com.aurahealth.shared.domain.SymptomLog
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.map
import kotlinx.datetime.Instant

class SymptomLogRepository(private val db: AuraDatabase) {

    /// One-shot synchronous read — used by iOS stores during init.
    fun allOnce(): List<SymptomLog> =
        db.symptomLogsQueries.selectAll().executeAsList().map(::rowToDomain)

    fun all(): Flow<List<SymptomLog>> =
        db.symptomLogsQueries.selectAll().asFlow().mapToList(Dispatchers.Default).map { rows ->
            rows.map(::rowToDomain)
        }

    fun upsert(log: SymptomLog) {
        db.transaction {
            db.symptomLogsQueries.upsert(
                id = log.id,
                symptom_name = log.symptomName,
                description = log.description,
                start_epoch_millis = log.startAt.toEpochMilliseconds(),
                end_epoch_millis = log.endAt?.toEpochMilliseconds(),
                severity = log.severity.toLong(),
                medication = log.medication,
                context_tags_csv = log.contextTags.joinToString(","),
                notes = log.notes,
                created_at_epoch_millis = log.createdAt.toEpochMilliseconds(),
                location_latitude = null,
                location_longitude = null,
                location_name = log.locationName,
                weather_code = null,
                weather_description = log.weatherDescription,
                temperature_celsius = log.temperatureCelsius,
                humidity_percent = log.humidityPercent?.toLong(),
                pressure_hpa = log.pressureHpa,
                air_quality_index = log.airQualityIndex?.toLong(),
                diagnosis_id = log.diagnosisId
            )
            // Reset photo refs to match the saved set. Cascade delete + insert
            // keeps the join cleanly in sync without churn for unchanged rows.
            db.symptomPhotosQueries.deleteForLog(log.id)
            for (photoId in log.photoIds) {
                db.symptomPhotosQueries.insert(
                    id = photoId,
                    symptom_log_id = log.id,
                    storage_file_name = "$photoId.enc",
                    created_at_epoch_millis = log.createdAt.toEpochMilliseconds()
                )
            }
        }
    }

    fun delete(id: String) {
        db.symptomLogsQueries.deleteById(id)
    }

    private fun rowToDomain(row: com.aurahealth.shared.db.Symptom_logs): SymptomLog {
        val photoIds = db.symptomPhotosQueries.selectForLog(row.id).executeAsList().map { it.id }
        return SymptomLog(
            id = row.id,
            symptomName = row.symptom_name,
            description = row.description,
            startAt = Instant.fromEpochMilliseconds(row.start_epoch_millis),
            endAt = row.end_epoch_millis?.let(Instant::fromEpochMilliseconds),
            severity = row.severity.toInt(),
            medication = row.medication,
            contextTags = if (row.context_tags_csv.isBlank()) emptyList() else row.context_tags_csv.split(","),
            notes = row.notes,
            createdAt = Instant.fromEpochMilliseconds(row.created_at_epoch_millis),
            locationName = row.location_name,
            weatherDescription = row.weather_description,
            temperatureCelsius = row.temperature_celsius,
            humidityPercent = row.humidity_percent?.toInt(),
            pressureHpa = row.pressure_hpa,
            airQualityIndex = row.air_quality_index?.toInt(),
            photoIds = photoIds,
            diagnosisId = row.diagnosis_id
        )
    }
}
