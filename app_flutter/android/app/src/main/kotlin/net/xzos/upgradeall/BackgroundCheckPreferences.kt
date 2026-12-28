package net.xzos.upgradeall

import android.content.Context
import org.json.JSONObject

/** Persists [BackgroundCheckConfig] and the last background check result. */
class BackgroundCheckPreferences(context: Context) {
    private val prefs = context.applicationContext
        .getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

    fun load(): BackgroundCheckConfig = BackgroundCheckConfig(
        enabled = prefs.getBoolean(KEY_ENABLED, BackgroundCheckConfig.DEFAULT_ENABLED),
        intervalHours = BackgroundCheckConfig.normalizeStoredInterval(
            prefs.getInt(KEY_INTERVAL_HOURS, BackgroundCheckConfig.DEFAULT_INTERVAL_HOURS),
        ),
        wifiOnly = prefs.getBoolean(KEY_WIFI_ONLY, BackgroundCheckConfig.DEFAULT_WIFI_ONLY),
        chargingOnly = prefs.getBoolean(KEY_CHARGING_ONLY, BackgroundCheckConfig.DEFAULT_CHARGING_ONLY),
        requireBatteryNotLow = prefs.getBoolean(
            KEY_BATTERY_NOT_LOW,
            BackgroundCheckConfig.DEFAULT_REQUIRE_BATTERY_NOT_LOW,
        ),
        notifyUpdates = prefs.getBoolean(KEY_NOTIFY_UPDATES, BackgroundCheckConfig.DEFAULT_NOTIFY_UPDATES),
    )

    fun update(changes: Map<String, Any?>): BackgroundCheckConfig {
        val next = load().merged(changes)
        prefs.edit()
            .putBoolean(KEY_ENABLED, next.enabled)
            .putInt(KEY_INTERVAL_HOURS, next.intervalHours)
            .putBoolean(KEY_WIFI_ONLY, next.wifiOnly)
            .putBoolean(KEY_CHARGING_ONLY, next.chargingOnly)
            .putBoolean(KEY_BATTERY_NOT_LOW, next.requireBatteryNotLow)
            .putBoolean(KEY_NOTIFY_UPDATES, next.notifyUpdates)
            .apply()
        return next
    }

    fun recordResult(summary: BackgroundCheckSummary, trigger: String, atMillis: Long = System.currentTimeMillis()) {
        prefs.edit()
            .putLong(KEY_LAST_RUN_AT, atMillis)
            .putString(KEY_LAST_TRIGGER, trigger)
            .putString(KEY_LAST_RESULT, summary.toJson().toString())
            .apply()
    }

    fun lastResultJson(): JSONObject? {
        val raw = prefs.getString(KEY_LAST_RESULT, null) ?: return null
        return try {
            JSONObject(raw)
                .put("finished_at", prefs.getLong(KEY_LAST_RUN_AT, 0L))
                .put("trigger", prefs.getString(KEY_LAST_TRIGGER, "") ?: "")
        } catch (_: Exception) {
            null
        }
    }

    companion object {
        const val PREFS_NAME: String = "upgradeall_background_check"
        private const val KEY_ENABLED = "auto_start_update"
        private const val KEY_INTERVAL_HOURS = "background_sync_time"
        private const val KEY_WIFI_ONLY = "background_wifi_only"
        private const val KEY_CHARGING_ONLY = "background_charging_only"
        private const val KEY_BATTERY_NOT_LOW = "background_battery_not_low"
        private const val KEY_NOTIFY_UPDATES = "notify_updates"
        private const val KEY_LAST_RUN_AT = "last_run_at"
        private const val KEY_LAST_TRIGGER = "last_trigger"
        private const val KEY_LAST_RESULT = "last_result"
    }
}
