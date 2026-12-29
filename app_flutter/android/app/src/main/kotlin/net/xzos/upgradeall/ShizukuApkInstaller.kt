package net.xzos.upgradeall

import android.content.Context
import android.content.pm.PackageManager
import android.os.ParcelFileDescriptor
import java.io.File
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit
import moe.shizuku.server.IRemoteProcess
import moe.shizuku.server.IShizukuService
import org.json.JSONObject
import rikka.shizuku.Shizuku

/**
 * Gap #12: Shizuku status, permission and APK installer.
 *
 * Shizuku 13.1.5 keeps `Shizuku.newProcess` private, so remote commands go
 * through the public AIDL `IShizukuService.Stub.asInterface(Shizuku.getBinder())
 * .newProcess(...)`. That avoids both reflection and hidden framework APIs
 * (`IPackageInstaller`), which the legacy installer needed stub jars for.
 */
object ShizukuSupport {
    private const val PERMISSION_REQUEST_CODE = 4093
    private const val PERMISSION_WAIT_MS = 60_000L
    private val managerPackages = listOf("moe.shizuku.privileged.api", "moe.shizuku.manager")

    fun isManagerInstalled(context: Context): Boolean = managerPackages.any { name ->
        try {
            context.packageManager.getPackageInfo(name, 0)
            true
        } catch (_: PackageManager.NameNotFoundException) {
            false
        } catch (_: Exception) {
            false
        }
    }

    fun status(context: Context): PrivilegedInstallLogic.ShizukuStatus {
        val alive = try {
            Shizuku.pingBinder()
        } catch (_: Throwable) {
            false
        }
        var granted = false
        var rationale = false
        var uid: Int? = null
        var version: Int? = null
        if (alive) {
            granted = try {
                Shizuku.checkSelfPermission() == PackageManager.PERMISSION_GRANTED
            } catch (_: Throwable) {
                false
            }
            if (!granted) {
                rationale = try {
                    Shizuku.shouldShowRequestPermissionRationale()
                } catch (_: Throwable) {
                    false
                }
            }
            uid = try {
                Shizuku.getUid()
            } catch (_: Throwable) {
                null
            }
            version = try {
                Shizuku.getVersion()
            } catch (_: Throwable) {
                null
            }
        }
        return PrivilegedInstallLogic.mapShizukuStatus(
            binderAlive = alive,
            permissionGranted = granted,
            rationaleDenied = rationale,
            managerInstalled = isManagerInstalled(context),
            uid = uid,
            version = version,
        )
    }

    /** Requests Shizuku permission and waits (bounded) for the user's answer. */
    fun requestPermission(context: Context): JSONObject {
        val before = status(context)
        if (before.ready || !before.binderAlive) return before.toJson().put("requested", false)
        val latch = CountDownLatch(1)
        val listener = Shizuku.OnRequestPermissionResultListener { requestCode, _ ->
            if (requestCode == PERMISSION_REQUEST_CODE) latch.countDown()
        }
        try {
            Shizuku.addRequestPermissionResultListener(listener)
            Shizuku.requestPermission(PERMISSION_REQUEST_CODE)
            latch.await(PERMISSION_WAIT_MS, TimeUnit.MILLISECONDS)
        } catch (_: Throwable) {
            // Report whatever the status is afterwards.
        } finally {
            try {
                Shizuku.removeRequestPermissionResultListener(listener)
            } catch (_: Throwable) {
            }
        }
        return status(context).toJson().put("requested", true)
    }
}

/** Runs `sh -c <script>` in the Shizuku server process (shell or root uid). */
internal object ShizukuShell : PrivilegedInstallLogic.PrivilegedShell {
    override fun run(
        script: String,
        stdinFile: File?,
        timeoutMs: Long,
    ): PrivilegedInstallLogic.CommandOutput? {
        val remote: IRemoteProcess = try {
            val binder = Shizuku.getBinder() ?: return null
            if (!binder.pingBinder()) return null
            IShizukuService.Stub.asInterface(binder)
                .newProcess(arrayOf("sh", "-c", script), null, null) ?: return null
        } catch (_: Throwable) {
            return null
        }
        val process = try {
            RemoteProcessAdapter(remote)
        } catch (_: Throwable) {
            return null
        }
        val output = ProcessStreams.pump(process, stdinFile, timeoutMs)
        if (output == null) {
            try {
                remote.destroy()
            } catch (_: Throwable) {
            }
        }
        return output
    }

    /** Adapts [IRemoteProcess] to [Process] so [ProcessStreams] can be reused. */
    private class RemoteProcessAdapter(private val remote: IRemoteProcess) : Process() {
        private val stdin = ParcelFileDescriptor.AutoCloseOutputStream(remote.outputStream)
        private val stdout = ParcelFileDescriptor.AutoCloseInputStream(remote.inputStream)
        private val stderr = ParcelFileDescriptor.AutoCloseInputStream(remote.errorStream)

        override fun getOutputStream() = stdin
        override fun getInputStream() = stdout
        override fun getErrorStream() = stderr

        override fun waitFor(): Int = remote.waitFor()

        override fun exitValue(): Int = try {
            if (!remote.alive()) remote.exitValue() else throw IllegalThreadStateException("process is alive")
        } catch (e: IllegalThreadStateException) {
            throw e
        } catch (_: Throwable) {
            -1
        }

        override fun destroy() {
            try {
                remote.destroy()
            } catch (_: Throwable) {
            }
        }

        override fun waitFor(timeout: Long, unit: TimeUnit): Boolean {
            val deadline = System.nanoTime() + unit.toNanos(timeout)
            while (true) {
                val alive = try {
                    remote.alive()
                } catch (_: Throwable) {
                    false
                }
                if (!alive) return true
                if (System.nanoTime() >= deadline) return false
                try {
                    Thread.sleep(50L)
                } catch (_: InterruptedException) {
                    return false
                }
            }
        }
    }
}

/** Gap #12: Shizuku APK installer for single and split APKs. */
class ShizukuApkInstaller(context: Context) {
    private val appContext: Context = context.applicationContext

    fun install(paths: List<String>, taskId: String?, packageName: String?): JSONObject {
        val status = ShizukuSupport.status(appContext)
        PrivilegedInstallLogic.shizukuUnavailable(status)?.let { (code, message) ->
            return InstallLogic.installResultJson(
                installer = PrivilegedInstallLogic.KIND_SHIZUKU_APK,
                status = "failure",
                taskId = taskId,
                packageName = packageName,
                message = message + " Choose another installer in Settings.",
                errorCode = code,
                extra = mapOf("shizuku_state" to status.state),
            )
        }
        val resolved = try {
            resolveFiles(appContext, paths, "shizuku")
        } catch (e: IllegalArgumentException) {
            return InstallLogic.installResultJson(
                installer = PrivilegedInstallLogic.KIND_SHIZUKU_APK,
                status = "failure",
                taskId = taskId,
                packageName = packageName,
                message = e.message ?: "Invalid APK input",
                errorCode = "invalid_artifact",
            )
        }
        verifyApkPackageName(
            context = appContext,
            files = resolved.files,
            expectedPackageName = packageName,
            installer = PrivilegedInstallLogic.KIND_SHIZUKU_APK,
            taskId = taskId,
        )?.let { failure ->
            resolved.cleanup()
            return failure
        }
        return try {
            PrivilegedInstallLogic.installWithSession(
            installer = PrivilegedInstallLogic.KIND_SHIZUKU_APK,
            shell = ShizukuShell,
            files = resolved.files,
            taskId = taskId,
            packageName = packageName,
            unavailableCode = "shizuku_unavailable",
            unavailableMessage = "Shizuku shell is not available or timed out.",
            )
        } finally {
            resolved.cleanup()
        }
    }
}
