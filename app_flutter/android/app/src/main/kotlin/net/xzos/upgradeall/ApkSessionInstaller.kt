package net.xzos.upgradeall

import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageInstaller
import android.os.Build
import java.io.File
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.atomic.AtomicInteger
import org.json.JSONObject

/**
 * Android [PackageInstaller] session installer for single and split APKs.
 *
 * APK bytes are streamed from getter-staged files into one session, the session
 * is committed with a mutable callback [PendingIntent] targeting the
 * non-exported [PackageInstallerStatusReceiver], and the terminal status is
 * delivered to the caller (which returns it to Flutter as an install result).
 */
class ApkSessionInstaller(context: Context) {
    private val appContext: Context = context.applicationContext

    /**
     * Starts a session install. Returns immediately with a failure result when
     * validation or session creation fails; otherwise returns null and invokes
     * [onComplete] once with the terminal install result.
     */
    fun install(
        paths: List<String>,
        taskId: String?,
        expectedPackageName: String?,
        onComplete: (JSONObject) -> Unit,
    ): JSONObject? {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
            !appContext.packageManager.canRequestPackageInstalls()
        ) {
            return InstallLogic.installResultJson(
                installer = InstallLogic.KIND_PACKAGE_INSTALLER,
                status = "failure",
                taskId = taskId,
                packageName = expectedPackageName,
                message = "Allow UpgradeAll to install unknown apps, then retry.",
                errorCode = "install_permission_required",
            )
        }
        val requestId = nextRequestId.incrementAndGet()
        val extractDir = File(appContext.cacheDir, "install-splits/" + requestId)
        val input = try {
            InstallLogic.resolveApkInputs(paths, extractDir)
        } catch (e: IllegalArgumentException) {
            return InstallLogic.installResultJson(
                installer = InstallLogic.KIND_PACKAGE_INSTALLER,
                status = "failure",
                taskId = taskId,
                packageName = expectedPackageName,
                message = e.message ?: "Invalid APK input",
                errorCode = "invalid_artifact",
            )
        }

        verifyApkPackageName(
            context = appContext,
            files = input.files,
            expectedPackageName = expectedPackageName,
            installer = InstallLogic.KIND_PACKAGE_INSTALLER,
            taskId = taskId,
        )?.let { failure ->
            extractDir.deleteRecursively()
            return failure
        }

        val packageInstaller = appContext.packageManager.packageInstaller
        var sessionId = -1
        var session: PackageInstaller.Session? = null
        try {
            val params = PackageInstaller.SessionParams(PackageInstaller.SessionParams.MODE_FULL_INSTALL)
            params.setSize(input.totalBytes)
            if (!expectedPackageName.isNullOrBlank() && Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                params.setAppPackageName(expectedPackageName)
            }
            sessionId = packageInstaller.createSession(params)
            InstallSessionRegistry.register(
                sessionId,
                PendingInstall(taskId, expectedPackageName, extractDir, onComplete),
            )
            session = packageInstaller.openSession(sessionId)
            input.files.forEachIndexed { index, file ->
                writeFile(session, InstallLogic.sessionEntryName(index, file), file)
            }
            val callback = Intent(appContext, PackageInstallerStatusReceiver::class.java)
                .setAction(PackageInstallerStatusReceiver.ACTION_INSTALL_STATUS)
                .putExtra(PackageInstallerStatusReceiver.EXTRA_REQUEST_ID, requestId)
            var flags = PendingIntent.FLAG_UPDATE_CURRENT
            // PackageInstaller fills status extras into the callback intent, so it must be mutable.
            flags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                flags or PendingIntent.FLAG_MUTABLE
            } else {
                flags
            }
            val pendingIntent = PendingIntent.getBroadcast(appContext, sessionId, callback, flags)
            session.commit(pendingIntent.intentSender)
            return null
        } catch (e: Exception) {
            if (sessionId >= 0) {
                InstallSessionRegistry.take(sessionId)
                try {
                    packageInstaller.abandonSession(sessionId)
                } catch (_: Exception) {
                }
            }
            extractDir.deleteRecursively()
            return InstallLogic.installResultJson(
                installer = InstallLogic.KIND_PACKAGE_INSTALLER,
                status = "failure",
                taskId = taskId,
                sessionId = if (sessionId >= 0) sessionId else null,
                packageName = expectedPackageName,
                message = e.message ?: "Failed to create install session",
                errorCode = "session_failed",
            )
        } finally {
            try {
                session?.close()
            } catch (_: Exception) {
            }
        }
    }

    private fun writeFile(session: PackageInstaller.Session, name: String, file: File) {
        file.inputStream().use { input ->
            session.openWrite(name, 0, file.length()).use { output ->
                input.copyTo(output, STREAM_BUFFER_BYTES)
                session.fsync(output)
            }
        }
    }

    companion object {
        private const val STREAM_BUFFER_BYTES = 64 * 1024
        private val nextRequestId = AtomicInteger(0)
    }
}

/**
 * Verifies the base APK's AndroidManifest package name against
 * [expectedPackageName] from the getter-sealed install plan before handing
 * off to PackageInstaller, Shizuku, or root pm.
 */
@Suppress("DEPRECATION")
internal fun verifyApkPackageName(
    context: Context,
    files: List<File>,
    expectedPackageName: String?,
    installer: String,
    taskId: String?,
): JSONObject? {
    val expected = expectedPackageName?.trim().orEmpty()
    if (expected.isEmpty()) return null
    val baseApk = files.firstOrNull() ?: return InstallLogic.installResultJson(
        installer = installer,
        status = "failure",
        taskId = taskId,
        packageName = expected,
        message = "At least one APK file is required.",
        errorCode = "invalid_artifact",
    )
    val archiveInfo = try {
        context.packageManager.getPackageArchiveInfo(baseApk.path, 0)
    } catch (_: Exception) {
        null
    }
    val mismatch = InstallLogic.verifyExpectedPackageName(expected, archiveInfo?.packageName)
        ?: return null
    return InstallLogic.installResultJson(
        installer = installer,
        status = "failure",
        taskId = taskId,
        packageName = expected,
        message = mismatch,
        errorCode = if (archiveInfo == null) "invalid_artifact" else "package_name_mismatch",
    )
}

internal data class PendingInstall(
    val taskId: String?,
    val expectedPackageName: String?,
    val extractDir: File,
    val onComplete: (JSONObject) -> Unit,
)

/** Tracks committed sessions until their terminal status callback arrives. */
internal object InstallSessionRegistry {
    private val pending = ConcurrentHashMap<Int, PendingInstall>()

    fun register(sessionId: Int, install: PendingInstall) {
        pending[sessionId] = install
    }

    fun peek(sessionId: Int): PendingInstall? = pending[sessionId]

    fun take(sessionId: Int): PendingInstall? = pending.remove(sessionId)
}
