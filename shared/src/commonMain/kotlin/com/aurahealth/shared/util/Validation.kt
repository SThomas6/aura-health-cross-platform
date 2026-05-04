package com.aurahealth.shared.util

import com.aurahealth.shared.domain.SymptomLog
import kotlinx.datetime.Instant

/// Validation results bubble up to the form. Caller renders these as the
/// error banner bullet list.
data class ValidationResult(val errors: List<String>) {
    val isValid: Boolean get() = errors.isEmpty()
}

object SymptomValidator {
    fun validate(
        symptomName: String,
        startAt: Instant,
        endAt: Instant?,
        severity: Int
    ): ValidationResult {
        val errors = mutableListOf<String>()
        if (symptomName.isBlank()) errors.add("Pick a symptom.")
        if (!Severity.isValid(severity)) errors.add("Severity must be between 1 and 10.")
        if (endAt != null && endAt < startAt) errors.add("End time must be after start time.")
        return ValidationResult(errors)
    }
}

object MedicationValidator {
    fun validateName(name: String): ValidationResult =
        if (name.isBlank()) ValidationResult(listOf("Add a medication name."))
        else ValidationResult(emptyList())

    fun validateWeeklyDays(days: Set<Int>): ValidationResult =
        if (days.isEmpty()) ValidationResult(listOf("Pick at least one weekday."))
        else ValidationResult(emptyList())
}

object DoctorVisitValidator {
    fun validateDoctorName(name: String): ValidationResult =
        if (name.isBlank()) ValidationResult(listOf("Add the doctor's name."))
        else ValidationResult(emptyList())
}
