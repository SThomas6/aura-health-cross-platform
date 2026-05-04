package com.aurahealth.shared.util

import kotlinx.datetime.Instant

/// "Lasted 2d 4h" / "Lasted 45m" formatter for symptom logs.
object DurationFormatter {
    fun format(start: Instant, end: Instant): String {
        val totalMinutes = ((end.toEpochMilliseconds() - start.toEpochMilliseconds()) / 60_000L).coerceAtLeast(0)
        val days = totalMinutes / (24 * 60)
        val hoursPart = (totalMinutes % (24 * 60)) / 60
        val minutesPart = totalMinutes % 60
        return when {
            days > 0 -> if (hoursPart > 0) "${days}d ${hoursPart}h" else "${days}d"
            hoursPart > 0 -> if (minutesPart > 0) "${hoursPart}h ${minutesPart}m" else "${hoursPart}h"
            else -> "${minutesPart}m"
        }
    }
}
