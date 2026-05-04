package com.aurahealth.shared.util

import kotlinx.datetime.Instant
import kotlinx.datetime.TimeZone
import kotlinx.datetime.toLocalDateTime

/// Derives an age bracket from a date of birth.
/// We never send the actual DOB to the AI — only the bracket.
object AgeRange {
    fun bucketFor(dob: Instant, now: Instant, zone: TimeZone = TimeZone.currentSystemDefault()): String {
        val dobYear = dob.toLocalDateTime(zone).year
        val nowYear = now.toLocalDateTime(zone).year
        val years = nowYear - dobYear
        return when {
            years < 18 -> "Under 18"
            years < 25 -> "18-24"
            years < 35 -> "25-34"
            years < 45 -> "35-44"
            years < 55 -> "45-54"
            years < 65 -> "55-64"
            years < 75 -> "65-74"
            else -> "75+"
        }
    }
}
