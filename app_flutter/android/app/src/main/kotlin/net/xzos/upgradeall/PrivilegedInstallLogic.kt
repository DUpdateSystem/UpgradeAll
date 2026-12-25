package net.xzos.upgradeall

import java.io.File
import java.util.Locale
import org.json.JSONObject

/**
 * Pure-Kotlin logic for the privileged APK installers (root via `su`, Shizuku
 * via the Shizuku server shell), installer preferences and staged artifact
 * cleanup. No Android framework classes are referenced, so everything here is
 * covered by plain JVM unit tests that CI runs through InstallLogicTest.
 */
object PrivilegedInstallLogic {
    const val KIND_ROOT_APK: String = "root_apk"
    const val KIND_SHIZUKU_APK: String = "shizuku_apk"

    const val METHOD_SYSTEM: String = "system"
    const val METHOD_SHIZUKU: String = "shizuku"
    const val METHOD_ROOT: String = "root"

    const val COMMAND_TIMEOUT_MS: Long = 180_000L

    /** Result of one privileged shell command. */
    data class CommandOutput(
        val exitCode: Int,
        val stdout: String,
        val stderr: String,
    ) {
        val combined: String get() = (stdout + "\n" + stderr).trim()
    }

    /** Runs `sh -c <script>` with elevated privileges, optionally piping [stdinFile]. */
    fun interface PrivilegedShell {
        /** Returns null when the privileged shell cannot be started. */
        fun run(script: String, stdinFile: File?, timeoutMs: Long): CommandOutput?
    }

    // ---------------------------------------------------------------------
    // Shell quoting and path validation
    // ---------------------------------------------------------------------

    /** POSIX single-quotes [value] so the shell treats it as one literal word. */
    fun posixSingleQuote(value: String): String = "'" + value.replace("'", "'\\''") + "'"

    class UnsafePathException(message: String) : IllegalArgumentException(message)

    /**
     * Validates one APK path for use in a privileged shell command and returns
     * its canonical file. Rejects control characters, non-.apk names, missing
     * files and anything that is not a readable, non-empty ZIP-based APK.
     */
    fun validateShellApkPath(path: String): File {
        val trimmed = path.trim()
        if (trimmed.isEmpty()) throw UnsafePathException("APK path is empty")
        if (trimmed.any { it.code < 0x20 || it.code == 0x7F }) {
            throw UnsafePathException("APK path contains control characters")
        }
        val file = File(trimmed)
        if (!file.isAbsolute) throw UnsafePathException("APK path must be absolute: " + trimmed)
        val canonical = try {
            file.canonicalFile
        } catch (e: Exception) {
            throw UnsafePathException("APK path cannot be resolved: " + trimmed)
        }
        if (canonical.path.any { it.code < 0x20 || it.code == 0x7F }) {
            throw UnsafePathException("APK path contains control characters")
        }
        if (!canonical.name.lowercase(Locale.ROOT).endsWith(".apk")) {
            throw UnsafePathException("Not an .apk file: " + canonical.name)
        }
        if (!canonical.exists()) throw UnsafePathException("APK file does not exist: " + canonical.path)
        if (!canonical.isFile) throw UnsafePathException("APK path is not a file: " + canonical.path)
        if (canonical.length() <= 0L) throw UnsafePathException("APK file is empty: " + canonical.name)
        if (!InstallLogic.hasZipMagic(canonical)) {
            throw UnsafePathException("APK file is not a ZIP archive: " + canonical.name)
        }
        return canonical
    }

    // ---------------------------------------------------------------------
    // pm session commands
    // ---------------------------------------------------------------------

    fun createSessionCommand(totalBytes: Long): String {
        require(totalBytes > 0L) { "total size must be positive" }
        return "pm install-create -S " + totalBytes
    }

    /**
     * Writes one APK into the session from stdin (`-`), so the privileged
     * shell never has to open app-private storage paths itself.
     */
    fun writeSessionCommand(sessionId: Int, splitName: String, sizeBytes: Long): String {
        require(sessionId >= 0) { "invalid session id" }
        require(sizeBytes > 0L) { "apk size must be positive" }
        require(splitName.matches(Regex("[A-Za-z0-9._-]+"))) { "unsafe split name" }
        return "pm install-write -S " + sizeBytes + " " + sessionId + " " + posixSingleQuote(splitName) + " -"
    }

    fun commitSessionCommand(sessionId: Int): String {
        require(sessionId >= 0) { "invalid session id" }
        return "pm install-commit " + sessionId
    }

    fun abandonSessionCommand(sessionId: Int): String {
        require(sessionId >= 0) { "invalid session id" }
        return "pm install-abandon " + sessionId
    }

    private val sessionIdRegex = Regex("created install session \\[(\\d+)\\]")
    private val failureRegex = Regex("Failure\\s*\\[([^\\]]*)\\]")
    private val installCodeRegex = Regex("(INSTALL_[A-Z0-9_]+)")

    /** Parses `Success: created install session [12345]`; null when absent. */
    fun parseSessionId(output: String): Int? {
        val match = sessionIdRegex.find(output) ?: return null
        return match.groupValues[1].toIntOrNull()
    }

    data class PmOutcome(
        val success: Boolean,
        val failureCode: String?,
        val message: String,
    )

    /**
     * Parses `pm` output such as `Success` or
     * `Failure [INSTALL_FAILED_VERSION_DOWNGRADE]`. A zero exit code without a
     * Failure line counts as success; anything else is a failure.
     */
    fun parsePmOutcome(output: CommandOutput): PmOutcome {
        val text = output.combined
        val failure = failureRegex.find(text)
        if (failure != null) {
            val detail = failure.groupValues[1].trim()
            val code = installCodeRegex.find(detail)?.groupValues?.get(1)
                ?: installCodeRegex.find(text)?.groupValues?.get(1)
            return PmOutcome(false, code ?: "INSTALL_FAILED", detail.ifEmpty { text })
        }
        val lines = text.lines().map { it.trim() }
        val hasSuccess = lines.any { it == "Success" || it.startsWith("Success:") }
        if (output.exitCode == 0 && (hasSuccess || !text.contains("Failure"))) {
            return PmOutcome(true, null, "Success")
        }
        val code = installCodeRegex.find(text)?.groupValues?.get(1)
        val message = text.ifEmpty { "pm exited with code " + output.exitCode }
        return PmOutcome(false, code ?: "INSTALL_FAILED", message)
    }

    // ---------------------------------------------------------------------
    // Session install flow
    // ---------------------------------------------------------------------

    private fun failure(
        installer: String,
        taskId: String?,
        packageName: String?,
        sessionId: Int?,
        message: String,
        errorCode: String,
        extra: Map<String, Any?> = emptyMap(),
    ): JSONObject = InstallLogic.installResultJson(
        installer = installer,
        status = "failure",
        taskId = taskId,
        sessionId = sessionId,
        packageName = packageName,
        message = message.take(MAX_MESSAGE_CHARS),
        errorCode = errorCode,
        extra = extra,
    )

    /**
     * Installs one APK or a split set through `pm install-create` /
     * `install-write` / `install-commit` on [shell]. [files] must already be
     * resolved APKs (see [InstallLogic.resolveApkInputs]).
     */
    fun installWithSession(
        installer: String,
        shell: PrivilegedShell,
        files: List<File>,
        taskId: String?,
        packageName: String?,
        unavailableCode: String,
        unavailableMessage: String,
    ): JSONObject {
        val validated = try {
            if (files.isEmpty()) throw UnsafePathException("At least one APK path is required")
            files.map { validateShellApkPath(it.path) }
        } catch (e: IllegalArgumentException) {
            return failure(installer, taskId, packageName, null, e.message ?: "Invalid APK input", "invalid_artifact")
        }
        val total = validated.sumOf { it.length() }

        fun run(script: String, stdin: File?): CommandOutput? = try {
            shell.run(script, stdin, COMMAND_TIMEOUT_MS)
        } catch (_: Exception) {
            null
        }

        val created = run(createSessionCommand(total), null)
            ?: return failure(installer, taskId, packageName, null, unavailableMessage, unavailableCode)
        val sessionId = parseSessionId(created.combined)
        if (sessionId == null) {
            val outcome = parsePmOutcome(created)
            return failure(
                installer,
                taskId,
                packageName,
                null,
                "Could not create install session: " + outcome.message,
                if (created.exitCode != 0 && outcome.failureCode == null) "session_create_failed" else (outcome.failureCode ?: "session_create_failed"),
                mapOf("exit_code" to created.exitCode),
            )
        }

        fun abandon() {
            run(abandonSessionCommand(sessionId), null)
        }

        validated.forEachIndexed { index, file ->
            val written = run(writeSessionCommand(sessionId, InstallLogic.sessionEntryName(index, file), file.length()), file)
            val outcome = written?.let { parsePmOutcome(it) }
            if (written == null || outcome == null || !outcome.success) {
                abandon()
                return failure(
                    installer,
                    taskId,
                    packageName,
                    sessionId,
                    "Failed to write " + file.name + " into install session: " +
                        (outcome?.message ?: unavailableMessage),
                    if (written == null) unavailableCode else (outcome?.failureCode ?: "session_write_failed"),
                    mapOf("split_name" to InstallLogic.sessionEntryName(index, file)),
                )
            }
        }

        val committed = run(commitSessionCommand(sessionId), null)
        if (committed == null) {
            abandon()
            return failure(installer, taskId, packageName, sessionId, unavailableMessage, unavailableCode)
        }
        val outcome = parsePmOutcome(committed)
        if (!outcome.success) {
            abandon()
            return failure(
                installer,
                taskId,
                packageName,
                sessionId,
                outcome.message,
                outcome.failureCode ?: "INSTALL_FAILED",
                mapOf("exit_code" to committed.exitCode),
            )
        }
        return InstallLogic.installResultJson(
            installer = installer,
            status = "success",
            taskId = taskId,
            sessionId = sessionId,
            packageName = packageName,
            statusCode = InstallLogic.STATUS_SUCCESS,
            statusName = "STATUS_SUCCESS",
            message = "Success",
            extra = mapOf("apk_count" to validated.size, "split" to (validated.size > 1)),
        )
    }

    // ---------------------------------------------------------------------
    // Installer preferences
    // ---------------------------------------------------------------------

    /** Normalizes persisted installer names (legacy values: System / Root / Shizuku). */
    fun normalizeInstallerMethod(value: String?): String = when (value?.trim()?.lowercase(Locale.ROOT)) {
        METHOD_SHIZUKU -> METHOD_SHIZUKU
        METHOD_ROOT -> METHOD_ROOT
        else -> METHOD_SYSTEM
    }

    // ---------------------------------------------------------------------
    // Shizuku status mapping
    // ---------------------------------------------------------------------

    data class ShizukuStatus(
        val state: String,
        val binderAlive: Boolean,
        val permissionGranted: Boolean,
        val managerInstalled: Boolean,
        val uid: Int?,
        val version: Int?,
        val message: String,
    ) {
        val ready: Boolean get() = state == "ready"

        fun toJson(): JSONObject = JSONObject()
            .put("format", "upgradeall-shizuku-status")
            .put("state", state)
            .put("ready", ready)
            .put("binder_alive", binderAlive)
            .put("permission_granted", permissionGranted)
            .put("manager_installed", managerInstalled)
            .put("uid", uid ?: JSONObject.NULL)
            .put("version", version ?: JSONObject.NULL)
            .put("message", message)
    }

    /**
     * Maps raw Shizuku probes to a status:
     * ready / permission_denied (permanently) / permission_required /
     * not_running (manager installed or Sui, binder dead) / not_installed.
     */
    fun mapShizukuStatus(
        binderAlive: Boolean,
        permissionGranted: Boolean,
        rationaleDenied: Boolean,
        managerInstalled: Boolean,
        uid: Int? = null,
        version: Int? = null,
    ): ShizukuStatus {
        val state: String
        val message: String
        when {
            binderAlive && permissionGranted -> {
                state = "ready"
                message = if (uid == 0) "Shizuku is ready (root)" else "Shizuku is ready"
            }
            binderAlive && rationaleDenied -> {
                state = "permission_denied"
                message = "Shizuku permission was denied. Allow UpgradeAll in the Shizuku app."
            }
            binderAlive -> {
                state = "permission_required"
                message = "Shizuku is running; grant UpgradeAll permission to install with Shizuku."
            }
            managerInstalled -> {
                state = "not_running"
                message = "Shizuku is installed but not running. Start Shizuku and retry."
            }
            else -> {
                state = "not_installed"
                message = "Shizuku is not installed."
            }
        }
        return ShizukuStatus(
            state = state,
            binderAlive = binderAlive,
            permissionGranted = binderAlive && permissionGranted,
            managerInstalled = managerInstalled || binderAlive,
            uid = if (binderAlive) uid else null,
            version = if (binderAlive) version else null,
            message = message,
        )
    }

    /** Error code + message when a Shizuku install cannot start, or null when ready. */
    fun shizukuUnavailable(status: ShizukuStatus): Pair<String, String>? =
        if (status.ready) null else ("shizuku_" + status.state) to status.message

    // ---------------------------------------------------------------------
    // Staged artifact cleanup (path confined)
    // ---------------------------------------------------------------------

    data class CleanupOutcome(
        val deleted: Boolean,
        val reason: String,
        val path: String,
    ) {
        fun toJson(): JSONObject = JSONObject()
            .put("deleted", deleted)
            .put("reason", reason)
            .put("path", path)
    }

    /**
     * Deletes [path] only when it is a regular file strictly inside one of
     * [stagingRoots] (after canonicalization, so `..` and symlinks cannot
     * escape). The now-empty per-task directory is removed as well, but never
     * the staging root itself.
     */
    fun deleteStagedArtifact(path: String, stagingRoots: List<File>): CleanupOutcome {
        val trimmed = path.trim()
        if (trimmed.isEmpty()) return CleanupOutcome(false, "empty_path", path)
        val target = File(trimmed)
        if (!target.isAbsolute) return CleanupOutcome(false, "not_absolute", path)
        val canonical = try {
            target.canonicalFile
        } catch (_: Exception) {
            return CleanupOutcome(false, "unresolvable", path)
        }
        val roots = stagingRoots.mapNotNull {
            try {
                it.canonicalFile
            } catch (_: Exception) {
                null
            }
        }
        val root = roots.firstOrNull { candidate ->
            canonical.path.startsWith(candidate.path.trimEnd(File.separatorChar) + File.separator)
        } ?: return CleanupOutcome(false, "outside_staging", canonical.path)
        if (!canonical.exists()) return CleanupOutcome(false, "missing", canonical.path)
        if (!canonical.isFile) return CleanupOutcome(false, "not_a_file", canonical.path)
        if (!canonical.delete()) return CleanupOutcome(false, "delete_failed", canonical.path)
        val parent = canonical.parentFile
        if (parent != null && parent.canonicalFile != root.canonicalFile &&
            parent.path.startsWith(root.path + File.separator) &&
            parent.listFiles()?.isEmpty() == true
        ) {
            parent.delete()
        }
        return CleanupOutcome(true, "deleted", canonical.path)
    }

    /** Getter-owned staging roots under the app's getter data dir. */
    fun stagingRoots(getterDataDir: File): List<File> = listOf(
        File(getterDataDir, "var/cache/distfiles"),
        File(getterDataDir, "downloads"),
    )

    private const val MAX_MESSAGE_CHARS = 2 * 1024
}
