package com.aurahealth.shared.domain

import kotlinx.datetime.Instant

/// Frequency for a medication reminder.
sealed interface MedicationFrequency {
    data object Daily : MedicationFrequency
    data class Weekly(val daysOfWeek: Set<Int>) : MedicationFrequency  // 1=Mon..7=Sun (ISO)
    data class OneOff(val at: Instant) : MedicationFrequency
}

data class MedicationReminder(
    val id: String,
    val name: String,
    val dosage: String,
    val frequency: MedicationFrequency,
    val timeOfDayMinutes: Int,           // 0..1439
    val enabled: Boolean,
    val createdAt: Instant
) {
    val hour: Int get() = timeOfDayMinutes / 60
    val minute: Int get() = timeOfDayMinutes % 60
}

enum class DoseStatus { Pending, Taken, Snoozed, Missed }

data class DoseEvent(
    val id: String,
    val medicationId: String,
    val scheduledAt: Instant,
    val status: DoseStatus,
    val actedAt: Instant
)
