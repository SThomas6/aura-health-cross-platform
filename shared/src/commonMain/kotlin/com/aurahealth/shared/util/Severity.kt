package com.aurahealth.shared.util

/// Severity utilities shared between platforms. Color values are exposed as
/// hex ints so each platform can convert: iOS via `Color(hex:)` and Android
/// via `Color(value)`.
object Severity {
    const val MIN = 1
    const val MAX = 10

    /// 10-stop mint→coral gradient. Index = severity - 1.
    private val scaleHex = intArrayOf(
        0x7FD3BF, 0x8FD4AE, 0xB5D79C, 0xD7D38A, 0xF0C37C,
        0xF5A36E, 0xF08864, 0xE56F5C, 0xD45854, 0xB3434B
    )

    fun colorHex(severity: Int): Int {
        val clamped = severity.coerceIn(MIN, MAX)
        return scaleHex[clamped - 1]
    }

    fun label(severity: Int): String = when (severity) {
        in 1..3 -> "Mild"
        in 4..6 -> "Moderate"
        in 7..8 -> "Severe"
        else -> "Critical"
    }

    fun isValid(severity: Int): Boolean = severity in MIN..MAX
}
