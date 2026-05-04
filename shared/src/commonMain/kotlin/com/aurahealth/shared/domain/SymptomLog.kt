package com.aurahealth.shared.domain

import kotlinx.datetime.Instant

/// Domain model for a symptom episode. Mirrors the iOS `SymptomLog` struct
/// and the Android `SymptomLogEntity`. Source of truth lives in this module;
/// platform DTOs are converted at the repository boundary.
data class SymptomLog(
    val id: String,
    val symptomName: String,
    val description: String,
    val startAt: Instant,
    val endAt: Instant?,                 // null = ongoing
    val severity: Int,                   // 1..10
    val medication: String,
    val contextTags: List<String>,
    val notes: String,
    val createdAt: Instant,
    // Environmental snapshot — all nullable, captured at save time.
    val locationName: String? = null,
    val weatherDescription: String? = null,
    val temperatureCelsius: Double? = null,
    val humidityPercent: Int? = null,
    val pressureHpa: Double? = null,
    val airQualityIndex: Int? = null,
    val photoIds: List<String> = emptyList(),
    val diagnosisId: String? = null
) {
    val isOngoing: Boolean get() = endAt == null
}
