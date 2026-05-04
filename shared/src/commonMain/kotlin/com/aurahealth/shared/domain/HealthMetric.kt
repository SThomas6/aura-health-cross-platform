package com.aurahealth.shared.domain

import kotlinx.datetime.Instant

enum class HealthMetric(
    val displayName: String,
    val unit: String
) {
    Steps("Steps", "steps"),
    HeartRate("Heart Rate", "bpm"),
    Sleep("Sleep", "hr"),
    Weight("Weight", "kg"),
    BodyFat("Body Fat", "%"),
    RespiratoryRate("Respiratory Rate", "br/min"),
    BloodOxygen("Blood Oxygen", "%"),
    BloodPressure("Blood Pressure", "mmHg")
}

enum class TrendDirection { Up, Down, Flat }

data class HealthMetricSnapshot(
    val metric: HealthMetric,
    val latestValue: String,             // pre-formatted for display
    val trendDirection: TrendDirection,
    val capturedAt: Instant
)
