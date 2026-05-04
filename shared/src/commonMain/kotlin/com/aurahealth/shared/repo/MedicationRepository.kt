package com.aurahealth.shared.repo

import app.cash.sqldelight.coroutines.asFlow
import app.cash.sqldelight.coroutines.mapToList
import com.aurahealth.shared.db.AuraDatabase
import com.aurahealth.shared.domain.DoseEvent
import com.aurahealth.shared.domain.DoseStatus
import com.aurahealth.shared.domain.MedicationFrequency
import com.aurahealth.shared.domain.MedicationReminder
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.map
import kotlinx.datetime.Instant

class MedicationRepository(private val db: AuraDatabase) {

    fun allRemindersOnce(): List<MedicationReminder> =
        db.medicationsQueries.selectAllReminders().executeAsList().map { it.toDomain() }

    fun reminders(): Flow<List<MedicationReminder>> =
        db.medicationsQueries.selectAllReminders().asFlow()
            .mapToList(Dispatchers.Default)
            .map { rows -> rows.map { it.toDomain() } }

    fun upsert(reminder: MedicationReminder) {
        val (kind, mask, oneOff) = encodeFrequency(reminder.frequency)
        db.medicationsQueries.upsertReminder(
            id = reminder.id,
            name = reminder.name,
            dosage = reminder.dosage,
            frequency_kind = kind,
            time_of_day_minutes = reminder.timeOfDayMinutes.toLong(),
            days_of_week_mask = mask.toLong(),
            one_off_at_epoch_millis = oneOff,
            enabled = if (reminder.enabled) 1L else 0L,
            created_at_epoch_millis = reminder.createdAt.toEpochMilliseconds()
        )
    }

    fun delete(id: String) {
        db.medicationsQueries.deleteReminder(id)
    }

    fun doseEvents(sinceEpochMillis: Long, untilEpochMillis: Long): Flow<List<DoseEvent>> =
        db.medicationsQueries.selectEventsForRange(sinceEpochMillis, untilEpochMillis).asFlow()
            .mapToList(Dispatchers.Default)
            .map { rows ->
                rows.map { r ->
                    DoseEvent(
                        id = r.id,
                        medicationId = r.medication_id,
                        scheduledAt = Instant.fromEpochMilliseconds(r.scheduled_at_epoch_millis),
                        status = DoseStatus.valueOf(r.status.replace("_", "").lowercase().replaceFirstChar { it.uppercase() }),
                        actedAt = Instant.fromEpochMilliseconds(r.acted_at_epoch_millis)
                    )
                }
            }

    fun upsertDose(event: DoseEvent) {
        db.medicationsQueries.insertEvent(
            id = event.id,
            medication_id = event.medicationId,
            scheduled_at_epoch_millis = event.scheduledAt.toEpochMilliseconds(),
            status = event.status.name.uppercase(),
            acted_at_epoch_millis = event.actedAt.toEpochMilliseconds()
        )
    }

    private fun encodeFrequency(f: MedicationFrequency): Triple<String, Int, Long?> = when (f) {
        is MedicationFrequency.Daily -> Triple("DAILY", 0, null)
        is MedicationFrequency.Weekly -> Triple("WEEKLY", encodeDays(f.daysOfWeek), null)
        is MedicationFrequency.OneOff -> Triple("ONE_OFF", 0, f.at.toEpochMilliseconds())
    }

    private fun encodeDays(days: Set<Int>): Int =
        days.fold(0) { acc, day -> acc or (1 shl (day - 1).coerceIn(0, 6)) }

    private fun decodeDays(mask: Int): Set<Int> =
        (1..7).filter { (mask shr (it - 1)) and 1 == 1 }.toSet()

    private fun decodeFrequency(kind: String, mask: Int, oneOff: Long?): MedicationFrequency = when (kind) {
        "DAILY" -> MedicationFrequency.Daily
        "WEEKLY" -> MedicationFrequency.Weekly(decodeDays(mask))
        "ONE_OFF" -> MedicationFrequency.OneOff(Instant.fromEpochMilliseconds(oneOff ?: 0))
        else -> MedicationFrequency.Daily
    }

    private fun com.aurahealth.shared.db.Medication_reminders.toDomain(): MedicationReminder =
        MedicationReminder(
            id = id,
            name = name,
            dosage = dosage,
            frequency = decodeFrequency(frequency_kind, days_of_week_mask.toInt(), one_off_at_epoch_millis),
            timeOfDayMinutes = time_of_day_minutes.toInt(),
            enabled = enabled == 1L,
            createdAt = Instant.fromEpochMilliseconds(created_at_epoch_millis)
        )
}
