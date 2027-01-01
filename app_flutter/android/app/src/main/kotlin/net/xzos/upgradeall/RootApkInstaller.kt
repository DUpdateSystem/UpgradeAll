package net.xzos.upgradeall

import android.content.Context
import java.io.ByteArrayOutputStream
import java.io.File
import java.util.concurrent.TimeUnit
import org.json.JSONObject

/**
 * Gap #13: root APK installer for single and split APKs.
 *
 * Runs `pm install-create` / `pm install-write` / `pm install-commit` through
 * `su -c`. APK bytes are piped into `pm install-write ... -` from the app
 * process, so root never needs to open app-private paths directly. The session
 * is abandoned on any write or commit failure.
 */
class RootApkInstaller(context: Context) {
    private val appContext: Context = context.applicationContext

    fun install(paths: List<String>, taskId: String?, packageName: String?): JSONObject {
        val resolved = try {
            resolveFiles(appContext, paths, "root")
        } catch (e: IllegalArgumentException) {
            return InstallLogic.installResultJson(
                installer = PrivilegedInstallLogic.KIND_ROOT_APK,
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
            installer = PrivilegedInstallLogic.KIND_ROOT_APK,
            taskId = taskId,
        )?.let { failure ->
            resolved.cleanup()
            return failure
        }
        if (!isRootAvailable()) {
            resolved.cleanup()
            return InstallLogic.installResultJson(
                installer = PrivilegedInstallLogic.KIND_ROOT_APK,
                status = "failure",
                taskId = taskId,
                packageName = packageName,
                message = "Root is not available or was not granted to UpgradeAll. Choose another installer in Settings.",
                errorCode = "root_unavailable",
            )
        }
        return try {
            PrivilegedInstallLogic.installWithSession(
            installer = PrivilegedInstallLogic.KIND_ROOT_APK,
            shell = RootShell,
            files = resolved.files,
            taskId = taskId,
            packageName = packageName,
            unavailableCode = "root_unavailable",
            unavailableMessage = "Root shell (su) is not available or timed out.",
            )
        } finally {
            resolved.cleanup()
        }
    }

    private fun isRootAvailable(): Boolean {
        val output = RootShell.run("id -u", null, ROOT_CHECK_TIMEOUT_MS) ?: return false
        return output.exitCode == 0 && output.stdout.trim().lines().lastOrNull()?.trim() == "0"
    }

    companion object {
        private const val ROOT_CHECK_TIMEOUT_MS = 15_000L
    }
}

/** Resolves single APKs, split lists and .apks/.xapk bundles into APK files. */
internal class ResolvedInstallFiles(val files: List<File>, private val extractDir: File) {
    /** Removes APKs extracted from a .apks/.xapk bundle. */
    fun cleanup() {
        extractDir.deleteRecursively()
    }
}

internal fun resolveFiles(context: Context, paths: List<String>, tag: String): ResolvedInstallFiles {
    val extractDir = File(context.cacheDir, "install-splits/" + tag + "-" + System.nanoTime())
    return try {
        ResolvedInstallFiles(InstallLogic.resolveApkInputs(paths, extractDir).files, extractDir)
    } catch (e: IllegalArgumentException) {
        extractDir.deleteRecursively()
        throw e
    }
}

/** Executes scripts through `su -c`, mirroring RootModulesBridge's process handling. */
internal object RootShell : PrivilegedInstallLogic.PrivilegedShell {
    override fun run(
        script: String,
        stdinFile: File?,
        timeoutMs: Long,
    ): PrivilegedInstallLogic.CommandOutput? {
        val process = try {
            ProcessBuilder("su", "-c", script).start()
        } catch (_: Exception) {
            return null
        }
        return ProcessStreams.pump(process, stdinFile, timeoutMs)
    }
}

/** Shared stdout/stderr draining and stdin piping for child processes. */
internal object ProcessStreams {
    private const val MAX_OUTPUT_BYTES = 512 * 1024

    fun pump(process: Process, stdinFile: File?, timeoutMs: Long): PrivilegedInstallLogic.CommandOutput? {
        val stdout = ByteArrayOutputStream()
        val stderr = ByteArrayOutputStream()
        val outThread = drain(process.inputStream, stdout)
        val errThread = drain(process.errorStream, stderr)
        val inThread = Thread {
            try {
                process.outputStream.use { sink ->
                    stdinFile?.inputStream()?.use { source -> source.copyTo(sink, 64 * 1024) }
                    sink.flush()
                }
            } catch (_: Exception) {
                // Broken pipe: the command exited early; exit status decides.
            }
        }.apply {
            isDaemon = true
            start()
        }
        // Process.waitFor(timeout) and destroyForcibly need API 26; minSdk is 24.
        val deadline = System.nanoTime() + TimeUnit.MILLISECONDS.toNanos(timeoutMs)
        var finished = false
        while (true) {
            try {
                process.exitValue()
                finished = true
                break
            } catch (_: IllegalThreadStateException) {
                // Still running.
            }
            if (System.nanoTime() >= deadline) break
            try {
                Thread.sleep(50L)
            } catch (_: InterruptedException) {
                break
            }
        }
        if (!finished) {
            process.destroy()
            return null
        }
        inThread.join(1_000L)
        outThread.join(1_000L)
        errThread.join(1_000L)
        val exit = try {
            process.exitValue()
        } catch (_: IllegalThreadStateException) {
            -1
        }
        return PrivilegedInstallLogic.CommandOutput(
            exit,
            String(stdout.toByteArray(), Charsets.UTF_8),
            String(stderr.toByteArray(), Charsets.UTF_8),
        )
    }

    private fun drain(stream: java.io.InputStream, sink: ByteArrayOutputStream): Thread = Thread {
        try {
            stream.use { input ->
                val buffer = ByteArray(8 * 1024)
                while (true) {
                    val read = input.read(buffer)
                    if (read < 0) break
                    synchronized(sink) {
                        val remaining = MAX_OUTPUT_BYTES - sink.size()
                        if (remaining > 0) sink.write(buffer, 0, minOf(read, remaining))
                    }
                }
            }
        } catch (_: Exception) {
        }
    }.apply {
        isDaemon = true
        start()
    }
}
