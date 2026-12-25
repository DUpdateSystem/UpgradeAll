package net.xzos.upgradeall.getter.platform

/**
 * Host-owned Google Play bridge callback registered by the Android application
 * layer (backed by gplayapi 4.0.1 in PlayBridgeClient).
 *
 * Implementations must be safe to call from Rust worker threads and must avoid
 * blocking the Android main thread.
 */
interface GooglePlayBridgeCallback {
    fun probeAnonymousJson(): String
    fun fetchReleaseJson(requestJson: String): String
}

/**
 * JNI entrypoint used by Rust platform_adapter for Google Play release and
 * anonymous checkin operations.
 */
@Suppress("unused")
object GooglePlayBridge {
    private const val UNAVAILABLE_PROBE_JSON =
        "{\"ok\":false,\"message\":\"Google Play bridge is not registered\"}"
    private const val UNAVAILABLE_RELEASE_JSON =
        "{\"status\":\"unavailable\",\"message\":\"Google Play bridge is not registered\"}"

    @Volatile
    private var delegate: GooglePlayBridgeCallback? = null

    fun register(callback: GooglePlayBridgeCallback?) {
        delegate = callback
    }

    fun unregisterIfSame(callback: GooglePlayBridgeCallback) {
        if (delegate === callback) {
            delegate = null
        }
    }

    @JvmStatic
    fun isAvailable(): Boolean = delegate != null

    @JvmStatic
    fun probeAnonymous(): String {
        val callback = delegate ?: return UNAVAILABLE_PROBE_JSON
        return try {
            callback.probeAnonymousJson()
        } catch (error: Exception) {
            val message = escapeJsonString(error.message ?: error.javaClass.simpleName)
            "{\"ok\":false,\"message\":\"$message\"}"
        }
    }

    @JvmStatic
    fun fetchRelease(requestJson: String): String {
        val callback = delegate ?: return UNAVAILABLE_RELEASE_JSON
        return try {
            callback.fetchReleaseJson(requestJson)
        } catch (error: Exception) {
            val message = escapeJsonString(error.message ?: error.javaClass.simpleName)
            "{\"status\":\"unavailable\",\"message\":\"$message\"}"
        }
    }

    internal fun escapeJsonString(value: String): String {
        val builder = StringBuilder(value.length + 16)
        for (ch in value) {
            when (ch) {
                '\\' -> builder.append("\\\\")
                '"' -> builder.append("\\\"")
                '\b' -> builder.append("\\b")
                '\u000c' -> builder.append("\\f")
                '\n' -> builder.append("\\n")
                '\r' -> builder.append("\\r")
                '\t' -> builder.append("\\t")
                else -> if (ch.code < 0x20) {
                    builder.append("\\u")
                    builder.append(ch.code.toString(16).padStart(4, '0'))
                } else {
                    builder.append(ch)
                }
            }
        }
        return builder.toString()
    }
}
