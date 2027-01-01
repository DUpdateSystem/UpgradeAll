package net.xzos.upgradeall.telemetry

import android.util.Log
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/** Receives error reports from Dart. */
interface TelemetryBackend {
    fun recordError(
        message: String,
        stackTrace: String?,
        fatal: Boolean,
        keys: Map<String, String>,
    )

    fun log(message: String)

    fun isCollectionEnabled(): Boolean = false

    fun setCollectionEnabled(enabled: Boolean) = Unit
}

/** Creates the backend for builds that ship one. */
interface TelemetryInstaller {
    fun create(): TelemetryBackend
}

/** Default backend for FOSS builds and platforms without telemetry. */
object NoOpTelemetryBackend : TelemetryBackend {
    override fun recordError(
        message: String,
        stackTrace: String?,
        fatal: Boolean,
        keys: Map<String, String>,
    ) = Unit

    override fun log(message: String) = Unit
}

/**
 * MethodChannel `net.xzos.upgradeall/telemetry`.
 *
 * The real backend lives in src/telemetry and is only compiled when the
 * optional telemetry Gradle script is applied, so this file never references
 * it directly. When the class is absent (FOSS / -Pfree builds) every call is
 * a no-op.
 */
object TelemetryBridge {
    const val CHANNEL = "net.xzos.upgradeall/telemetry"
    private const val TAG = "UpgradeAllTelemetry"
    private const val INSTALLER_CLASS =
        "net.xzos.upgradeall.telemetry.OptionalTelemetryInstaller"

    @Volatile
    private var backend: TelemetryBackend? = null

    fun register(messenger: BinaryMessenger) {
        MethodChannel(messenger, CHANNEL).setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "isAvailable" -> result.success(backend() !== NoOpTelemetryBackend)
                    "getCollectionEnabled" -> {
                        try {
                            result.success(backend().isCollectionEnabled())
                        } catch (error: Throwable) {
                            Log.w(TAG, "failed to read telemetry preference", error)
                            result.error("telemetry.read_failed", null, null)
                        }
                    }
                    "setCollectionEnabled" -> {
                        val enabled = call.arguments as? Boolean
                        if (enabled == null) {
                            result.error("telemetry.invalid_argument", null, null)
                        } else {
                            try {
                                backend().setCollectionEnabled(enabled)
                                result.success(true)
                            } catch (error: Throwable) {
                                Log.w(TAG, "failed to update telemetry preference", error)
                                result.error("telemetry.update_failed", null, null)
                            }
                        }
                    }
                    "recordError" -> {
                        val message = call.argument<String>("message") ?: "Unknown error"
                        val stack = call.argument<String>("stackTrace")
                        val fatal = call.argument<Boolean>("fatal") ?: false
                        val keys = readKeys(call.argument<Map<*, *>>("keys"))
                        backend().recordError(message, stack, fatal, keys)
                        result.success(null)
                    }
                    "log" -> {
                        call.argument<String>("message")?.let { backend().log(it) }
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            } catch (error: Throwable) {
                // Telemetry must never crash the app.
                Log.w(TAG, "telemetry call failed", error)
                result.success(null)
            }
        }
    }

    private fun backend(): TelemetryBackend {
        backend?.let { return it }
        synchronized(this) {
            backend?.let { return it }
            val created = loadOptionalBackend()
            backend = created
            return created
        }
    }

    private fun loadOptionalBackend(): TelemetryBackend {
        return try {
            val installer = Class.forName(INSTALLER_CLASS)
                .getDeclaredConstructor()
                .newInstance() as? TelemetryInstaller
            installer?.create() ?: NoOpTelemetryBackend
        } catch (missing: ClassNotFoundException) {
            NoOpTelemetryBackend
        } catch (error: Throwable) {
            Log.w(TAG, "optional telemetry backend unavailable", error)
            NoOpTelemetryBackend
        }
    }

    private fun readKeys(raw: Map<*, *>?): Map<String, String> {
        if (raw == null) return emptyMap()
        val keys = LinkedHashMap<String, String>()
        for ((key, value) in raw) {
            if (key != null && value != null) keys[key.toString()] = value.toString()
        }
        return keys
    }
}
