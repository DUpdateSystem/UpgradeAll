package net.xzos.upgradeall

import org.json.JSONArray
import org.json.JSONObject

/**
 * Classifies failures to load the getter native library (`libapi_proxy.so`).
 *
 * Nothing runs on the normal startup path: callers only invoke this from the
 * `catch` of a failed bridge call, so a healthy launch never inspects ABIs.
 */
object NativeLibraryLoadFailure {
    const val ABI_MISMATCH_CODE = "bridge.abi_mismatch"
    const val NATIVE_UNAVAILABLE_CODE = "bridge.native_unavailable"

    /** True when the throwable chain shows the native library could not be loaded. */
    fun isLoadFailure(error: Throwable): Boolean {
        var current: Throwable? = error
        var depth = 0
        while (current != null && depth < 16) {
            if (current is UnsatisfiedLinkError) return true
            if (current is ExceptionInInitializerError || current is NoClassDefFoundError) {
                val message = current.message.orEmpty()
                if (message.contains("NativeLib") || current.cause is UnsatisfiedLinkError) return true
            }
            current = current.cause
            depth++
        }
        return false
    }

    fun errorCode(error: Throwable): String =
        if (isLoadFailure(error)) ABI_MISMATCH_CODE else NATIVE_UNAVAILABLE_CODE

    /** JSON details with the device's exact architecture, read only after a failure. */
    fun deviceAbiDetails(supportedAbis: Array<String>?, message: String?): String {
        val abis = supportedAbis?.filter { it.isNotBlank() }.orEmpty()
        return JSONObject()
            .put("platform", "android")
            .put("primary_abi", abis.firstOrNull() ?: "unknown")
            .put("supported_abis", JSONArray(abis))
            .put("cause", message ?: JSONObject.NULL)
            .toString()
    }

    fun rootMessage(error: Throwable): String? {
        var current: Throwable = error
        var depth = 0
        while (current.cause != null && current.cause !== current && depth < 16) {
            current = current.cause!!
            depth++
        }
        return current.message ?: error.message
    }
}
