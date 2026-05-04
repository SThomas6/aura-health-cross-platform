package com.aurahealth.shared.domain

import kotlinx.datetime.Instant

data class DoctorVisit(
    val id: String,
    val doctorName: String,              // PII — never sent to AI
    val visitDate: Instant,
    val summary: String,
    val coveredLogIds: Set<String>,      // symptom logs the doctor cleared at this visit
    val diagnosisIds: List<String>,
    val createdAt: Instant
)

data class DoctorDiagnosis(
    val id: String,
    val visitId: String,
    val label: String,                   // e.g. "Migraine" — sent to AI
    val notes: String,                   // private — never sent to AI
    val linkedLogIds: Set<String>
)
