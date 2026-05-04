package com.aurahealth.shared.domain

import kotlinx.datetime.Instant

data class HealthCondition(
    val id: String,
    val name: String,
    val notes: String,
    val createdAt: Instant
)
