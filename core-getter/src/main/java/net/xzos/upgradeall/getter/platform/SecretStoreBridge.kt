package net.xzos.upgradeall.getter.platform

/**
 * Host-owned secret storage callback registered by the Android application layer
 * (for example backed by Android Keystore in HostSecretStore).
 *
 * Raw secret values cross this boundary only inside [put] and [getForHost], and
 * must never be logged, echoed in error messages, or forwarded to Lua or Flutter.
 */
interface HostSecretStoreCallback {
    fun has(ref: String): Boolean
    fun put(ref: String, value: String)
    fun delete(ref: String): Boolean
    fun getForHost(ref: String): String?
}

/**
 * JNI entrypoint used by Rust platform_adapter to access the host secret store.
 *
 * Integer result codes avoid letting exceptions or raw credential values cross
 * JNI error paths:
 * - [RESULT_OK] / [RESULT_FALSE] = 0
 * - [RESULT_TRUE] = 1
 * - [RESULT_UNAVAILABLE] = -1
 * - [RESULT_INVALID_REF] = -2
 * - [RESULT_ERROR] = -3
 */
@Suppress("unused")
object SecretStoreBridge {
    const val RESULT_OK: Int = 0
    const val RESULT_FALSE: Int = 0
    const val RESULT_TRUE: Int = 1
    const val RESULT_UNAVAILABLE: Int = -1
    const val RESULT_INVALID_REF: Int = -2
    const val RESULT_ERROR: Int = -3

    @Volatile
    private var delegate: HostSecretStoreCallback? = null

    fun register(callback: HostSecretStoreCallback?) {
        delegate = callback
    }

    fun unregisterIfSame(callback: HostSecretStoreCallback) {
        if (delegate === callback) {
            delegate = null
        }
    }

    @JvmStatic
    fun isRegistered(): Boolean = delegate != null

    @JvmStatic
    fun has(ref: String): Int {
        val store = delegate ?: return RESULT_UNAVAILABLE
        return try {
            if (store.has(ref)) RESULT_TRUE else RESULT_FALSE
        } catch (_: IllegalArgumentException) {
            RESULT_INVALID_REF
        } catch (_: Exception) {
            RESULT_ERROR
        }
    }

    @JvmStatic
    fun put(ref: String, value: String): Int {
        val store = delegate ?: return RESULT_UNAVAILABLE
        return try {
            store.put(ref, value)
            RESULT_OK
        } catch (_: IllegalArgumentException) {
            RESULT_INVALID_REF
        } catch (_: Exception) {
            RESULT_ERROR
        }
    }

    @JvmStatic
    fun delete(ref: String): Int {
        val store = delegate ?: return RESULT_UNAVAILABLE
        return try {
            if (store.delete(ref)) RESULT_TRUE else RESULT_FALSE
        } catch (_: IllegalArgumentException) {
            RESULT_INVALID_REF
        } catch (_: Exception) {
            RESULT_ERROR
        }
    }

    @JvmStatic
    fun getForHost(ref: String): String? {
        val store = delegate ?: return null
        return try {
            store.getForHost(ref)
        } catch (_: Exception) {
            null
        }
    }
}
