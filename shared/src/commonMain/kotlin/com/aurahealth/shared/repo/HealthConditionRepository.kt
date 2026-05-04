package com.aurahealth.shared.repo

import app.cash.sqldelight.coroutines.asFlow
import app.cash.sqldelight.coroutines.mapToList
import com.aurahealth.shared.db.AuraDatabase
import com.aurahealth.shared.domain.HealthCondition
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.map
import kotlinx.datetime.Instant

class HealthConditionRepository(private val db: AuraDatabase) {

    fun allOnce(): List<HealthCondition> =
        db.healthConditionsQueries.selectAll().executeAsList().map { r ->
            HealthCondition(
                id = r.id,
                name = r.name,
                notes = r.notes,
                createdAt = Instant.fromEpochMilliseconds(r.created_at_epoch_millis)
            )
        }

    fun conditions(): Flow<List<HealthCondition>> =
        db.healthConditionsQueries.selectAll().asFlow()
            .mapToList(Dispatchers.Default)
            .map { rows ->
                rows.map { r ->
                    HealthCondition(
                        id = r.id,
                        name = r.name,
                        notes = r.notes,
                        createdAt = Instant.fromEpochMilliseconds(r.created_at_epoch_millis)
                    )
                }
            }

    fun upsert(c: HealthCondition) {
        db.healthConditionsQueries.upsert(
            id = c.id,
            name = c.name,
            notes = c.notes,
            created_at_epoch_millis = c.createdAt.toEpochMilliseconds()
        )
    }

    fun delete(id: String) {
        db.healthConditionsQueries.deleteById(id)
    }
}
