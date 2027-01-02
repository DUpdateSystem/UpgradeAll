package net.xzos.upgradeall

import android.app.Activity
import android.content.Intent
import android.content.pm.PackageManager
import com.google.zxing.client.android.Intents
import com.journeyapps.barcodescanner.ScanOptions
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

private val fingerprint = Regex("[0-9a-f]{64}")

// Never pass arbitrary QR contents, raw bytes or camera frames to Flutter.
internal fun scannedFingerprint(format: String?, text: String?): String =
    if (format == ScanOptions.QR_CODE && text != null && fingerprint.matches(text)) text else ""

internal class PairingScanner(private val activity: Activity) : MethodChannel.MethodCallHandler {
    private var pending: MethodChannel.Result? = null
    private var owner: String? = null

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        val id = call.arguments as? String ?: return result.success(null)
        when (call.method) {
            "cancel" -> {
                if (owner == id) cancel()
                result.success(null)
            }
            "scan" -> {
                if (pending != null || activity.isFinishing || activity.isDestroyed ||
                    !activity.packageManager.hasSystemFeature(PackageManager.FEATURE_CAMERA_ANY)
                ) return result.success(null)
                owner = id
                pending = result
                try {
                    // CaptureActivity requests CAMERA on entry, not at app startup.
                    val intent = ScanOptions()
                        .setDesiredBarcodeFormats(ScanOptions.QR_CODE)
                        .setBeepEnabled(false)
                        .setBarcodeImageEnabled(false)
                        .setTimeout(30_000)
                        .addExtra(Intents.Scan.SHOW_MISSING_CAMERA_PERMISSION_DIALOG, false)
                        .createScanIntent(activity)
                    @Suppress("DEPRECATION")
                    activity.startActivityForResult(intent, REQUEST_CODE)
                } catch (_: RuntimeException) {
                    complete(Activity.RESULT_CANCELED, null)
                }
            }
            else -> result.notImplemented()
        }
    }

    fun cancel() {
        if (owner == null) return
        owner = null
        // Keep the request slot until Android returns the old result.
        activity.finishActivity(REQUEST_CODE)
    }

    fun complete(resultCode: Int, data: Intent?) {
        val reply = pending ?: return
        val accept = owner != null && resultCode == Activity.RESULT_OK
        pending = null
        owner = null
        reply.success(
            if (accept) scannedFingerprint(
                data?.getStringExtra(Intents.Scan.RESULT_FORMAT),
                data?.getStringExtra(Intents.Scan.RESULT),
            ) else null,
        )
    }

    companion object {
        const val REQUEST_CODE = 4096
    }
}
