package net.xzos.upgradeall

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageInstaller
import android.os.Build

/**
 * Receives PackageInstaller session status callbacks.
 *
 * Declared with android:exported="false"; only the system (holding the
 * PendingIntent created by [ApkSessionInstaller]) delivers to it.
 */
class PackageInstallerStatusReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val status = intent.getIntExtra(PackageInstaller.EXTRA_STATUS, InstallLogic.STATUS_FAILURE)
        val sessionId = intent.getIntExtra(PackageInstaller.EXTRA_SESSION_ID, -1)
        val mapped = InstallLogic.mapSessionStatus(status)
        val message = intent.getStringExtra(PackageInstaller.EXTRA_STATUS_MESSAGE)
        val installedPackage = intent.getStringExtra(PackageInstaller.EXTRA_PACKAGE_NAME)

        if (mapped.outcome == InstallLogic.SessionOutcome.PENDING_USER_ACTION) {
            val confirmation = confirmationIntent(intent)
            if (confirmation != null) {
                confirmation.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                try {
                    context.startActivity(confirmation)
                    return
                } catch (_: Exception) {
                    // Fall through and report the failure below.
                }
            }
            complete(
                sessionId,
                InstallLogic.mapSessionStatus(InstallLogic.STATUS_FAILURE),
                installedPackage,
                "Could not open the install confirmation dialog",
            )
            return
        }

        if (!mapped.outcome.terminal) return
        complete(sessionId, mapped, installedPackage, message)
    }

    private fun complete(
        sessionId: Int,
        mapped: InstallLogic.SessionStatus,
        installedPackage: String?,
        message: String?,
    ) {
        val pending = InstallSessionRegistry.take(sessionId) ?: return
        pending.extractDir.deleteRecursively()
        val result = InstallLogic.sessionResultJson(
            mapped = mapped,
            taskId = pending.taskId,
            sessionId = if (sessionId >= 0) sessionId else null,
            packageName = installedPackage ?: pending.expectedPackageName,
            message = message,
        )
        pending.onComplete(result)
    }

    private fun confirmationIntent(intent: Intent): Intent? {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            intent.getParcelableExtra(Intent.EXTRA_INTENT, Intent::class.java)
        } else {
            @Suppress("DEPRECATION")
            intent.getParcelableExtra<Intent>(Intent.EXTRA_INTENT)
        }
    }

    companion object {
        const val ACTION_INSTALL_STATUS: String = "net.xzos.upgradeall.action.INSTALL_STATUS"
        const val EXTRA_REQUEST_ID: String = "net.xzos.upgradeall.extra.REQUEST_ID"
    }
}
