package net.xzos.upgradeall.getter.platform

import android.os.Build
import java.io.ByteArrayOutputStream
import java.io.File
import java.io.InputStream
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicBoolean
import org.json.JSONArray
import org.json.JSONObject

/**
 * Android root module manager bridge for Magisk, KernelSU, and APatch.
 *
 * Called both from Rust (platform_adapter::android) via JNI static methods
 * and from Kotlin (HostBridgeChannelHandler). Gracefully degrades on
 * non-root devices without throwing.
 */
@Suppress("unused")
object RootModulesBridge {
    private const val DETECT_TIMEOUT_MS = 10_000L
    private const val LIST_TIMEOUT_MS = 15_000L
    private const val INSTALL_TIMEOUT_MS = 180_000L
    private const val MAX_OUTPUT_BYTES = 512 * 1024
    private const val DETECT_CACHE_TTL_MS = 10_000L

    private val cacheLock = Any()
    private var cachedManagers: List<DetectedRootManager>? = null
    private var cachedAtMs: Long = 0L

    @JvmStatic
    fun detect(): String = detectWithCache(forceRefresh = false)

    @JvmStatic
    fun detectForce(): String = detectWithCache(forceRefresh = true)

    fun detectManagers(forceRefresh: Boolean = false): Pair<List<DetectedRootManager>, String?> {
        val now = System.currentTimeMillis()
        if (!forceRefresh) {
            synchronized(cacheLock) {
                val cached = cachedManagers
                if (cached != null && (now - cachedAtMs) in 0L..DETECT_CACHE_TTL_MS) {
                    return cached to null
                }
            }
        }
        val result = runSuCommand(RootModuleLogic.buildDetectCommand(), DETECT_TIMEOUT_MS)
        if (result == null) {
            synchronized(cacheLock) {
                cachedManagers = emptyList()
                cachedAtMs = System.currentTimeMillis()
            }
            return emptyList<DetectedRootManager>() to "su command unavailable or timed out"
        }
        val managers = if (result.exitCode == 0 || result.stdout.isNotEmpty()) {
            RootModuleLogic.parseDetectOutput(result.stdout)
        } else {
            emptyList()
        }
        val error = if (result.exitCode != 0 && managers.isEmpty()) {
            result.stderr.trim().ifEmpty { "su exited with code ${result.exitCode}" }
        } else {
            null
        }
        synchronized(cacheLock) {
            cachedManagers = managers
            cachedAtMs = System.currentTimeMillis()
        }
        return managers to error
    }

    private fun detectWithCache(forceRefresh: Boolean): String {
        val (managers, error) = detectManagers(forceRefresh)
        val managersArray = JSONArray()
        for (manager in managers) {
            managersArray.put(
                JSONObject()
                    .put("kind", manager.kind.id)
                    .put("binary_path", manager.binaryPath)
                    .put("version", manager.version ?: JSONObject.NULL),
            )
        }
        return JSONObject()
            .put("root", managers.isNotEmpty())
            .put("detected", managers.isNotEmpty())
            .put("manager", managers.firstOrNull()?.kind?.id ?: JSONObject.NULL)
            .put("managers", managersArray)
            .put("error", error ?: JSONObject.NULL)
            .toString()
    }

    @JvmStatic
    fun listModules(): String {
        val result = runSuCommand(RootModuleLogic.buildListModulesCommand(), LIST_TIMEOUT_MS)
        if (result == null) {
            return JSONObject()
                .put("status", "root_unavailable")
                .put("modules", JSONArray())
                .put("error", "su command unavailable or timed out")
                .toString()
        }
        if (result.exitCode != 0 && result.stdout.isBlank()) {
            return JSONObject()
                .put("status", "root_unavailable")
                .put("modules", JSONArray())
                .put("error", result.stderr.trim().ifEmpty { "su exited with code ${result.exitCode}" })
                .toString()
        }
        val modules = RootModuleLogic.parseListModulesOutput(result.stdout)
        val modulesArray = JSONArray()
        for (module in modules) {
            modulesArray.put(
                JSONObject()
                    .put("kind", "magisk_module")
                    .put("module_id", module.moduleId)
                    .put("name", module.name ?: JSONObject.NULL)
                    .put("version_name", module.versionName ?: JSONObject.NULL)
                    .put("version_code", module.versionCode ?: JSONObject.NULL)
                    .put("author", module.author ?: JSONObject.NULL)
                    .put("description", module.description ?: JSONObject.NULL)
                    .put("enabled", module.enabled)
                    .put("pending_reboot", module.pendingReboot)
                    .put("remove_marked", module.removeMarked),
            )
        }
        return JSONObject()
            .put("status", "ok")
            .put("modules", modulesArray)
            .put("error", JSONObject.NULL)
            .toString()
    }

    @JvmStatic
    fun installModule(requestJson: String): String {
        val request = try {
            JSONObject(requestJson)
        } catch (error: Exception) {
            return installErrorJson("invalid_request", "Invalid install request JSON: ${error.message}")
        }
        val rawZipPath = request.optString("zip_path", "").trim()
        val requestedManagerId = if (request.has("manager") && !request.isNull("manager")) {
            request.optString("manager", "").trim().takeIf { it.isNotEmpty() }
        } else {
            null
        }
        val requestedManager = if (requestedManagerId != null) {
            RootManagerKind.fromId(requestedManagerId)
                ?: return installErrorJson("invalid_request", "Unsupported root manager '$requestedManagerId'")
        } else {
            null
        }

        val validatedZipPath = try {
            val file = File(rawZipPath)
            if (!file.exists() || !file.isFile) {
                return installErrorJson("invalid_request", "Module zip file does not exist")
            }
            RootModuleLogic.validateModuleZipPath(rawZipPath, file.canonicalPath)
        } catch (error: Exception) {
            return installErrorJson("invalid_request", error.message ?: "Invalid module zip path")
        }

        val (managers, detectError) = detectManagers(forceRefresh = false)
        if (managers.isEmpty()) {
            return installErrorJson(
                "root_unavailable",
                detectError ?: "No supported root module manager detected",
            )
        }
        val selected = if (requestedManager != null) {
            managers.firstOrNull { it.kind == requestedManager }
                ?: return installErrorJson(
                    "root_unavailable",
                    "Requested manager '${requestedManager.id}' is not available on this device",
                )
        } else {
            managers.first()
        }

        val command = RootModuleLogic.buildInstallCommand(
            manager = selected.kind,
            binaryPath = selected.binaryPath,
            validatedZipPath = validatedZipPath,
        )
        val result = runSuCommand(command, INSTALL_TIMEOUT_MS)
            ?: return installErrorJson("failed", "Module install command timed out or su failed to start")

        val status = if (result.exitCode == 0) "ok" else "failed"
        val errorMessage = if (result.exitCode == 0) {
            null
        } else {
            result.stderr.trim().ifEmpty { "Installer exited with code ${result.exitCode}" }
        }
        return JSONObject()
            .put("status", status)
            .put("manager", selected.kind.id)
            .put("exit_code", result.exitCode)
            .put("stdout", result.stdout)
            .put("stderr", result.stderr)
            .put("error", errorMessage ?: JSONObject.NULL)
            .toString()
    }

    private fun installErrorJson(status: String, message: String): String = JSONObject()
        .put("status", status)
        .put("manager", JSONObject.NULL)
        .put("exit_code", -1)
        .put("stdout", "")
        .put("stderr", "")
        .put("error", message)
        .toString()

    private fun runSuCommand(command: String, timeoutMs: Long): RootCommandResult? {
        val process = try {
            ProcessBuilder("su", "-c", command).start()
        } catch (_: Exception) {
            return null
        }

        val stdoutStream = ByteArrayOutputStream()
        val stderrStream = ByteArrayOutputStream()
        val stdoutThread = startDrainThread(process.inputStream, stdoutStream, "root-stdout")
        val stderrThread = startDrainThread(process.errorStream, stderrStream, "root-stderr")

        val finished = awaitProcess(process, timeoutMs)
        if (!finished) {
            destroyProcess(process)
            stdoutThread.interrupt()
            stderrThread.interrupt()
            return null
        }
        stdoutThread.join(1_000L)
        stderrThread.join(1_000L)

        val exitCode = try {
            process.exitValue()
        } catch (_: IllegalThreadStateException) {
            -1
        }
        return RootCommandResult(
            exitCode = exitCode,
            stdout = String(stdoutStream.toByteArray(), Charsets.UTF_8),
            stderr = String(stderrStream.toByteArray(), Charsets.UTF_8),
        )
    }

    private fun awaitProcess(process: Process, timeoutMs: Long): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            return process.waitFor(timeoutMs, TimeUnit.MILLISECONDS)
        }
        val done = AtomicBoolean(false)
        val waiter = Thread({
            try {
                process.waitFor()
                done.set(true)
            } catch (_: InterruptedException) {
                // Caller timed out and will destroy the process.
            }
        }, "root-wait")
        waiter.isDaemon = true
        waiter.start()
        waiter.join(timeoutMs)
        if (!done.get()) {
            waiter.interrupt()
        }
        return done.get()
    }

    private fun destroyProcess(process: Process) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            process.destroyForcibly()
        } else {
            process.destroy()
        }
    }

    private fun startDrainThread(
        input: InputStream,
        output: ByteArrayOutputStream,
        name: String,
    ): Thread {
        val thread = Thread({
            val buffer = ByteArray(4096)
            try {
                while (true) {
                    val read = input.read(buffer)
                    if (read <= 0) break
                    val remaining = MAX_OUTPUT_BYTES - output.size()
                    if (remaining > 0) {
                        output.write(buffer, 0, minOf(read, remaining))
                    }
                }
            } catch (_: Exception) {
                // Stream closed or interrupted.
            } finally {
                try {
                    input.close()
                } catch (_: Exception) {
                }
            }
        }, name)
        thread.isDaemon = true
        thread.start()
        return thread
    }
}
