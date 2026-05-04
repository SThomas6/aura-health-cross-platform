package com.aurahealth.shared.db

import app.cash.sqldelight.db.SqlDriver

/// Each platform supplies its own [SqlDriver]:
/// - Android: backed by `AndroidSqliteDriver` over `SupportSQLiteOpenHelper`.
///   The Android wrapper must call `AndroidContextHolder.context = appContext`
///   from `Application.onCreate()` before constructing any repository.
/// - iOS: backed by Touchlab `NativeSqliteDriver`.
///
/// Both drivers enable `PRAGMA foreign_keys = ON` after open so cascade
/// deletes from the schema's `ON DELETE CASCADE` clauses actually fire.
expect class DatabaseDriverFactory() {
    fun createDriver(): SqlDriver
}
