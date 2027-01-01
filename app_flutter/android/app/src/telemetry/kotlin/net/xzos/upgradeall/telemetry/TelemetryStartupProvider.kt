package net.xzos.upgradeall.telemetry

import android.content.ContentProvider
import android.content.ContentValues
import android.content.Context
import android.content.SharedPreferences
import android.content.pm.PackageManager
import android.database.Cursor
import android.net.Uri
import android.util.Log
import com.google.firebase.FirebaseApp
import com.google.firebase.analytics.FirebaseAnalytics
import com.google.firebase.crashlytics.FirebaseCrashlytics
import com.google.firebase.perf.FirebasePerformance

/** Restores the user's choice before activities or background workers start. */
class TelemetryStartupProvider : ContentProvider() {
    override fun onCreate(): Boolean {
        try {
            val ctx = context ?: return true
            if (FirebaseApp.getApps(ctx).isEmpty()) {
                FirebaseApp.initializeApp(ctx)
            }
            synchronized(RemoteTelemetrySettings) {
                RemoteTelemetrySettings.ensureInitialized(ctx)
            }
        } catch (error: Throwable) {
            Log.w("UpgradeAllTelemetry", "failed to restore telemetry preference", error)
        }
        return true
    }

    override fun query(
        uri: Uri,
        projection: Array<out String>?,
        selection: String?,
        selectionArgs: Array<out String>?,
        sortOrder: String?,
    ): Cursor? = null

    override fun getType(uri: Uri): String? = null
    override fun insert(uri: Uri, values: ContentValues?): Uri? = null
    override fun delete(uri: Uri, selection: String?, selectionArgs: Array<out String>?): Int = 0
    override fun update(
        uri: Uri,
        values: ContentValues?,
        selection: String?,
        selectionArgs: Array<out String>?,
    ): Int = 0
}

internal object RemoteTelemetrySettings {
    private const val PREFS_NAME = "upgradeall_telemetry"
    private const val KEY_ENABLED = "collection_enabled"

    private var context: Context? = null
    private lateinit var prefs: SharedPreferences
    private var initialized = false

    @Volatile
    var enabled: Boolean = true
        private set

    fun ensureInitialized(fallback: Context? = null) {
        if (initialized) return
        val ctx = fallback ?: FirebaseApp.getInstance().applicationContext
        context = ctx
        prefs = ctx.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        enabled = try {
            prefs.getBoolean(KEY_ENABLED, true)
        } catch (_: ClassCastException) {
            false
        }
        initialized = true
        apply(enabled)
    }

    fun read(): Boolean {
        ensureInitialized()
        return enabled
    }

    fun set(value: Boolean) {
        if (!value) {
            ensureInitialized()
            // Stop collection before waiting for the disk write.
            enabled = false
            try {
                apply(false)
            } finally {
                try {
                    FirebaseCrashlytics.getInstance().deleteUnsentReports()
                } catch (error: Throwable) {
                    Log.w("UpgradeAllTelemetry", "failed to delete unsent reports", error)
                }
                check(prefs.edit().putBoolean(KEY_ENABLED, false).commit()) {
                    "Cannot save telemetry preference"
                }
            }
            return
        }
        ensureInitialized()
        if (!prefs.edit().putBoolean(KEY_ENABLED, true).commit()) {
            enabled = false
            prefs.edit().putBoolean(KEY_ENABLED, false).apply()
            apply(false)
            error("Cannot save telemetry preference")
        }
        try {
            apply(true)
            enabled = true
        } catch (error: Throwable) {
            enabled = false
            prefs.edit().putBoolean(KEY_ENABLED, false).commit()
            runCatching { apply(false) }
            throw error
        }
    }

    fun apply(value: Boolean) {
        val ctx = checkNotNull(context)
        var failure: Throwable? = null
        fun update(name: String, action: () -> Unit) {
            try {
                action()
            } catch (error: Throwable) {
                Log.w("UpgradeAllTelemetry", "failed to update $name collection", error)
                if (failure == null) failure = error
            }
        }
        update("crash") {
            // Debug and profile builds keep crash uploads disabled by the manifest.
            @Suppress("DEPRECATION")
            val metadata = ctx.packageManager
                .getApplicationInfo(ctx.packageName, PackageManager.GET_META_DATA)
                .metaData
            val crashReportingAllowed =
                metadata?.getBoolean("firebase_crashlytics_collection_enabled", true) ?: true
            FirebaseCrashlytics.getInstance()
                .setCrashlyticsCollectionEnabled(value && crashReportingAllowed)
        }
        update("analytics") {
            FirebaseAnalytics.getInstance(ctx).setAnalyticsCollectionEnabled(value)
        }
        update("performance") {
            FirebasePerformance.getInstance().isPerformanceCollectionEnabled = value
        }
        failure?.let { throw it }
    }
}
