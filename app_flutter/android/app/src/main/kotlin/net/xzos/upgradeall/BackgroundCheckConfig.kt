package net.xzos.upgradeall

import org.json.JSONArray
import org.json.JSONObject

/**
 * User preferences for WorkManager periodic background update checks (M3).
 *
 * Defaults follow the legacy app: `auto_start_update` defaulted to true and
 * `background_sync_time` defaulted to 18 hours. Pure Kotlin/JSON so it can be
 * unit tested on the JVM.
 */
data class BackgroundCheckConfig(
    val enabled: Boolean = DEFAULT_ENABLED,
    val intervalHours: Int = DEFAULT_INTERVAL_HOURS,
    val wifiOnly: Boolean = DEFAULT_WIFI_ONLY,
    val chargingOnly: Boolean = DEFAULT_CHARGING_ONLY,
    val requireBatteryNotLow: Boolean = DEFAULT_REQUIRE_BATTERY_NOT_LOW,
    val notifyUpdates: Boolean = DEFAULT_NOTIFY_UPDATES,
) {
    /** Interval in minutes, never below the WorkManager periodic minimum. */
    val intervalMinutes: Long
        get() = maxOf(intervalHours.toLong() * 60L, MIN_PERIODIC_MINUTES)

    fun toJson(): JSONObject = JSONObject()
        .put("enabled", enabled)
        .put("interval_hours", intervalHours)
        .put("wifi_only", wifiOnly)
        .put("charging_only", chargingOnly)
        .put("require_battery_not_low", requireBatteryNotLow)
        .put("notify_updates", notifyUpdates)
        .put("interval_options_hours", JSONArray(INTERVAL_OPTIONS_HOURS))

    /**
     * Applies a partial update. Missing or JSON-null keys keep the current
     * value. Throws [IllegalArgumentException] for wrong types or an interval
     * outside [MIN_INTERVAL_HOURS]..[MAX_INTERVAL_HOURS].
     */
    fun merged(update: Map<String, Any?>): BackgroundCheckConfig = copy(
        enabled = readBoolean(update, "enabled", enabled),
        intervalHours = readInterval(update, intervalHours),
        wifiOnly = readBoolean(update, "wifi_only", wifiOnly),
        chargingOnly = readBoolean(update, "charging_only", chargingOnly),
        requireBatteryNotLow = readBoolean(update, "require_battery_not_low", requireBatteryNotLow),
        notifyUpdates = readBoolean(update, "notify_updates", notifyUpdates),
    )

    companion object {
        const val DEFAULT_ENABLED: Boolean = true
        const val DEFAULT_INTERVAL_HOURS: Int = 18
        const val DEFAULT_WIFI_ONLY: Boolean = false
        const val DEFAULT_CHARGING_ONLY: Boolean = false
        const val DEFAULT_REQUIRE_BATTERY_NOT_LOW: Boolean = true
        const val DEFAULT_NOTIFY_UPDATES: Boolean = true

        const val MIN_INTERVAL_HOURS: Int = 1
        const val MAX_INTERVAL_HOURS: Int = 168

        /** WorkManager's minimum period for periodic work. */
        const val MIN_PERIODIC_MINUTES: Long = 15L

        val INTERVAL_OPTIONS_HOURS: List<Int> = listOf(6, 12, 18, 24, 48)

        /** Normalizes a persisted interval; out-of-range values fall back to the default. */
        fun normalizeStoredInterval(hours: Int): Int =
            if (hours in MIN_INTERVAL_HOURS..MAX_INTERVAL_HOURS) hours else DEFAULT_INTERVAL_HOURS

        private fun present(update: Map<String, Any?>, key: String): Boolean =
            update.containsKey(key) && update[key] != null && update[key] != JSONObject.NULL

        private fun readBoolean(update: Map<String, Any?>, key: String, current: Boolean): Boolean {
            if (!present(update, key)) return current
            return update[key] as? Boolean
                ?: throw IllegalArgumentException("$key must be a boolean")
        }

        private fun readInterval(update: Map<String, Any?>, current: Int): Int {
            if (!present(update, "interval_hours")) return current
            val raw = update["interval_hours"]
            val hours = when (raw) {
                is Int -> raw
                is Long -> raw.toInt()
                is Number -> raw.toDouble().let { if (it % 1.0 == 0.0) it.toInt() else null }
                is String -> raw.toIntOrNull()
                else -> null
            } ?: throw IllegalArgumentException("interval_hours must be an integer")
            if (hours !in MIN_INTERVAL_HOURS..MAX_INTERVAL_HOURS) {
                throw IllegalArgumentException(
                    "interval_hours must be between $MIN_INTERVAL_HOURS and $MAX_INTERVAL_HOURS",
                )
            }
            return hours
        }
    }
}
