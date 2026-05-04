package com.aurahealth.shared.db

import android.content.Context
import androidx.sqlite.db.SupportSQLiteDatabase
import app.cash.sqldelight.db.AfterVersion
import app.cash.sqldelight.db.SqlDriver
import app.cash.sqldelight.driver.android.AndroidSqliteDriver

/// `androidApp.AuraApplication.onCreate` must set [AndroidContextHolder.context]
/// before any repo is constructed. We can't pass it through the parameterless
/// `expect class DatabaseDriverFactory()` constructor without breaking the iOS
/// actual.
object AndroidContextHolder {
    var context: Context? = null
}

actual class DatabaseDriverFactory actual constructor() {
    actual fun createDriver(): SqlDriver {
        val ctx = AndroidContextHolder.context
            ?: error("AndroidContextHolder.context must be set in Application.onCreate")
        return AndroidSqliteDriver(
            schema = AuraDatabase.Schema,
            context = ctx,
            name = "aura.db",
            callback = object : AndroidSqliteDriver.Callback(AuraDatabase.Schema) {
                override fun onOpen(db: SupportSQLiteDatabase) {
                    super.onOpen(db)
                    db.setForeignKeyConstraintsEnabled(true)
                }
            }
        )
    }
}
