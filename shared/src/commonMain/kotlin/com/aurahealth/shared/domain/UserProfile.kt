package com.aurahealth.shared.domain

import kotlinx.datetime.Instant

enum class BiologicalSex(val displayName: String) {
    Female("Female"),
    Male("Male"),
    Intersex("Intersex"),
    PreferNotToSay("Prefer not to say")
}

data class UserProfile(
    val displayName: String,
    val dateOfBirth: Instant?,           // exact date never leaves the device
    val biologicalSex: BiologicalSex?
)

data class HealthReport(
    val id: String,
    val generatedAt: Instant,
    val totalLogCount: Int,
    val averageSeverity: Double?,
    val compressedBytes: Long,
    val uncompressedBytes: Long
)
