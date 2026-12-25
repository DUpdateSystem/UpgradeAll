package net.xzos.upgradeall

import android.content.Context
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch

/**
 * Registers the narrow host bridge [MethodChannel] for Keystore-backed secret
 * slots and the anonymous-first [PlayBridgeClient].
 *
 * Raw secret reads (e.g. `secrets.get`) are intentionally never exposed.
 */
class HostBridgeChannelHandler(context: Context) : MethodChannel.MethodCallHandler {
    private val secretStore = HostSecretStore(context.applicationContext)
    private val playBridgeClient = PlayBridgeClient(secretStore)
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.IO)
    private val mainHandler = Handler(Looper.getMainLooper())
    private var channel: MethodChannel? = null

    fun register(messenger: BinaryMessenger) {
        val methodChannel = MethodChannel(messenger, CHANNEL_NAME)
        methodChannel.setMethodCallHandler(this)
        channel = methodChannel
    }

    fun dispose() {
        channel?.setMethodCallHandler(null)
        channel = null
        scope.cancel()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        val args = call.arguments as? Map<*, *> ?: emptyMap<Any?, Any?>()
        when (call.method) {
            "secrets.has" -> runBlockingSecretOp(result) {
                val ref = requireStringArg(args, "ref")
                secretStore.has(ref)
            }

            "secrets.put" -> runBlockingSecretOp(result) {
                val ref = requireStringArg(args, "ref")
                val value = requireStringArg(args, "value")
                secretStore.put(ref, value)
                if (isPlayCredentialRef(ref)) {
                    playBridgeClient.invalidateAccountSession()
                }
                true
            }

            "secrets.delete" -> runBlockingSecretOp(result) {
                val ref = requireStringArg(args, "ref")
                val deleted = secretStore.delete(ref)
                if (isPlayCredentialRef(ref)) {
                    playBridgeClient.invalidateAccountSession()
                }
                deleted
            }

            "play.status" -> runAsync(result, "play.status_failed") {
                playBridgeClient.status().toString()
            }

            "play.probeAnonymous" -> runAsync(result, "play.probe_failed") {
                playBridgeClient.probeAnonymous().toString()
            }

            "play.fetchDetails" -> runAsync(result, "play.details_failed") {
                val packageName = requireStringArg(args, "package_name")
                val mode = (args["mode"] as? String) ?: PlayBridgeClient.MODE_ANONYMOUS
                playBridgeClient.fetchAppDetails(packageName, mode).toString()
            }

            "play.resolveDownload" -> runAsync(result, "play.delivery_failed") {
                val packageName = requireStringArg(args, "package_name")
                val versionCode = (args["version_code"] as? Number)?.toLong()
                val offerType = (args["offer_type"] as? Number)?.toInt()
                val mode = (args["mode"] as? String) ?: PlayBridgeClient.MODE_ANONYMOUS
                playBridgeClient.resolveDownload(
                    packageName = packageName,
                    versionCode = versionCode,
                    offerType = offerType,
                    preferredMode = mode,
                ).toString()
            }

            "play.authenticateAas" -> runAsync(result, "play.auth_failed") {
                val email = requireStringArg(args, "email")
                val aasToken = requireStringArg(args, "aas_token")
                playBridgeClient.authenticateWithAas(email, aasToken).toString()
            }

            "play.reset" -> runAsync(result, "play.reset_failed") {
                playBridgeClient.reset().toString()
            }

            // Intentionally never expose secrets.get or list values.
            else -> result.notImplemented()
        }
    }

    private fun runBlockingSecretOp(
        result: MethodChannel.Result,
        operation: () -> Any?,
    ) {
        scope.launch {
            try {
                val value = operation()
                mainHandler.post { result.success(value) }
            } catch (e: CancellationException) {
                throw e
            } catch (e: IllegalArgumentException) {
                mainHandler.post {
                    result.error("secrets.invalid_argument", e.message, null)
                }
            } catch (e: Exception) {
                mainHandler.post {
                    result.error("secrets.error", e.message ?: "Secret store operation failed", null)
                }
            }
        }
    }

    private fun runAsync(
        result: MethodChannel.Result,
        errorCode: String,
        operation: suspend () -> String,
    ) {
        scope.launch {
            try {
                val json = operation()
                mainHandler.post { result.success(json) }
            } catch (e: CancellationException) {
                throw e
            } catch (e: IllegalArgumentException) {
                mainHandler.post {
                    result.error("play.invalid_argument", e.message, null)
                }
            } catch (e: Exception) {
                mainHandler.post {
                    result.error(errorCode, e.message ?: "Play bridge call failed", null)
                }
            }
        }
    }

    private fun requireStringArg(args: Map<*, *>, key: String): String {
        val value = args[key] as? String
        if (value.isNullOrEmpty()) {
            throw IllegalArgumentException("$key is required")
        }
        return value
    }

    private fun isPlayCredentialRef(ref: String): Boolean =
        ref == PlayBridgeClient.REF_EMAIL || ref == PlayBridgeClient.REF_AAS_TOKEN

    companion object {
        const val CHANNEL_NAME: String = "net.xzos.upgradeall/host_bridge"
    }
}
