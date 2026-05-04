package com.aurahealth.shared.domain

import kotlinx.datetime.Instant

enum class AnalysisGuidance(val displayName: String) {
    AllClear("All clear"),
    Attention("Needs attention")
}

data class AnalysisRun(
    val id: String,
    val completedAt: Instant,
    val guidance: AnalysisGuidance,
    val headline: String,
    val summaryMarkdown: String,
    val includedLogIds: List<String>,
    val includedHealthMetrics: List<String>
)
