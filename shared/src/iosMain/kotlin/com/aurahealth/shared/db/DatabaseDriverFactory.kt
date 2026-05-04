package com.aurahealth.shared.db

import app.cash.sqldelight.db.SqlDriver
import app.cash.sqldelight.driver.native.NativeSqliteDriver
import co.touchlab.sqliter.DatabaseConfiguration

actual class DatabaseDriverFactory actual constructor() {
    actual fun createDriver(): SqlDriver = NativeSqliteDriver(
        schema = AuraDatabase.Schema,
        name = "aura.db",
        onConfiguration = { config: DatabaseConfiguration ->
            config.copy(extendedConfig = config.extendedConfig.copy(foreignKeyConstraints = true))
        }
    )
}
