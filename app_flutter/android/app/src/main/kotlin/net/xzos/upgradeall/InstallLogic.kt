package net.xzos.upgradeall

import java.io.File
import java.util.Locale
import java.util.zip.ZipFile
import org.json.JSONObject

/**
 * Pure-Kotlin install logic shared by the Android PackageInstaller session
 * installer, SAF export, external open and the root Magisk module handoff.
 *
 * Nothing in this file touches Android framework classes, so it runs in plain
 * JVM unit tests on CI without an emulator.
 */
object InstallLogic {
    // android.content.pm.PackageInstaller status constants (stable API values).
    const val STATUS_PENDING_USER_ACTION: Int = -1
    const val STATUS_SUCCESS: Int = 0
    const val STATUS_FAILURE: Int = 1
    const val STATUS_FAILURE_BLOCKED: Int = 2
    const val STATUS_FAILURE_ABORTED: Int = 3
    const val STATUS_FAILURE_INVALID: Int = 4
    const val STATUS_FAILURE_CONFLICT: Int = 5
    const val STATUS_FAILURE_STORAGE: Int = 6
    const val STATUS_FAILURE_INCOMPATIBLE: Int = 7
    const val STATUS_FAILURE_TIMEOUT: Int = 8

    const val MIME_APK: String = "application/vnd.android.package-archive"
    const val MIME_ZIP: String = "application/zip"
    const val MIME_OCTET: String = "application/octet-stream"

    const val INSTALL_RESULT_FORMAT: String = "upgradeall-install-result"
    const val INSTALL_RESULT_VERSION: Int = 1

    const val KIND_PACKAGE_INSTALLER: String = "package_installer"
    const val KIND_MAGISK_MODULE: String = "magisk_module"

    /** Outcome of one PackageInstaller status callback. */
    enum class SessionOutcome(val wireName: String, val terminal: Boolean) {
        PENDING_USER_ACTION("pending_user_action", false),
        SUCCESS("success", true),
        ABORTED("aborted", true),
        FAILURE("failure", true),
    }

    data class SessionStatus(
        val outcome: SessionOutcome,
        val statusCode: Int,
        val statusName: String,
    )

    fun statusName(status: Int): String = when (status) {
        STATUS_PENDING_USER_ACTION -> "STATUS_PENDING_USER_ACTION"
        STATUS_SUCCESS -> "STATUS_SUCCESS"
        STATUS_FAILURE -> "STATUS_FAILURE"
        STATUS_FAILURE_BLOCKED -> "STATUS_FAILURE_BLOCKED"
        STATUS_FAILURE_ABORTED -> "STATUS_FAILURE_ABORTED"
        STATUS_FAILURE_INVALID -> "STATUS_FAILURE_INVALID"
        STATUS_FAILURE_CONFLICT -> "STATUS_FAILURE_CONFLICT"
        STATUS_FAILURE_STORAGE -> "STATUS_FAILURE_STORAGE"
        STATUS_FAILURE_INCOMPATIBLE -> "STATUS_FAILURE_INCOMPATIBLE"
        STATUS_FAILURE_TIMEOUT -> "STATUS_FAILURE_TIMEOUT"
        else -> "STATUS_UNKNOWN($status)"
    }

    fun mapSessionStatus(status: Int): SessionStatus {
        val outcome = when (status) {
            STATUS_PENDING_USER_ACTION -> SessionOutcome.PENDING_USER_ACTION
            STATUS_SUCCESS -> SessionOutcome.SUCCESS
            STATUS_FAILURE_ABORTED -> SessionOutcome.ABORTED
            else -> SessionOutcome.FAILURE
        }
        return SessionStatus(outcome, status, statusName(status))
    }

    /** A validated install input: one or more APK files for one session. */
    data class ApkInstallInput(
        val files: List<File>,
        val split: Boolean,
    ) {
        val totalBytes: Long get() = files.sumOf { it.length() }
    }

    class InstallInputException(message: String) : IllegalArgumentException(message)

    private val zipMagics = listOf(
        byteArrayOf(0x50, 0x4B, 0x03, 0x04),
        byteArrayOf(0x50, 0x4B, 0x05, 0x06),
        byteArrayOf(0x50, 0x4B, 0x07, 0x08),
    )

    /**
     * Verifies that [actualPackageName] parsed from the APK matches
     * [expectedPackageName] from the getter-sealed install plan.
     * Returns null when valid, or a human-readable error message on mismatch.
     */
    fun verifyExpectedPackageName(
        expectedPackageName: String?,
        actualPackageName: String?,
    ): String? {
        val expected = expectedPackageName?.trim().orEmpty()
        if (expected.isEmpty()) return null
        val actual = actualPackageName?.trim().orEmpty()
        if (actual.isEmpty()) {
            return "Could not read package name from APK."
        }
        if (actual != expected) {
            return "APK package name ($actual) does not match expected package ($expected)."
        }
        return null
    }

    fun hasZipMagic(file: File): Boolean {
        val header = ByteArray(4)
        val read = try {
            file.inputStream().use { it.read(header) }
        } catch (_: Exception) {
            return false
        }
        if (read < 4) return false
        return zipMagics.any { magic -> magic.indices.all { header[it] == magic[it] } }
    }

    private fun validateApkFile(file: File) {
        if (!file.exists()) throw InstallInputException("APK file does not exist: " + file.path)
        if (!file.isFile) throw InstallInputException("APK path is not a file: " + file.path)
        if (!file.canRead()) throw InstallInputException("APK file is not readable: " + file.path)
        if (file.length() <= 0L) throw InstallInputException("APK file is empty: " + file.path)
        if (!file.name.lowercase(Locale.ROOT).endsWith(".apk")) {
            throw InstallInputException("Not an .apk file: " + file.name)
        }
        if (!hasZipMagic(file)) {
            throw InstallInputException("APK file is not a ZIP archive: " + file.name)
        }
    }

    /**
     * Resolves staged paths into the APK list for one session.
     *
     * Accepted shapes:
     * - one .apk file: single APK session;
     * - several .apk files: split APK session;
     * - one directory containing .apk files (an extracted split set);
     * - one .apks / .xapk bundle: its .apk entries are extracted into [extractDir].
     */
    fun resolveApkInputs(paths: List<String>, extractDir: File? = null): ApkInstallInput {
        val cleaned = paths.map { it.trim() }.filter { it.isNotEmpty() }
        if (cleaned.isEmpty()) throw InstallInputException("At least one APK path is required")
        val files = cleaned.map { File(it) }
        val resolved: List<File> = when {
            files.size == 1 && files[0].isDirectory -> {
                val children = files[0].listFiles()
                    ?.filter { it.isFile && it.name.lowercase(Locale.ROOT).endsWith(".apk") }
                    ?: emptyList()
                if (children.isEmpty()) {
                    throw InstallInputException("Directory contains no .apk files: " + files[0].path)
                }
                children
            }
            files.size == 1 && isSplitBundleName(files[0].name) -> {
                val bundle = files[0]
                if (!bundle.isFile) throw InstallInputException("Bundle does not exist: " + bundle.path)
                val dir = extractDir
                    ?: throw InstallInputException("Split bundle extraction directory is unavailable")
                extractApksFromBundle(bundle, dir)
            }
            else -> files
        }
        resolved.forEach { validateApkFile(it) }
        val ordered = orderBaseFirst(resolved)
        val names = ordered.map { it.name.lowercase(Locale.ROOT) }
        if (names.toSet().size != names.size) {
            throw InstallInputException("Duplicate APK file names in split set")
        }
        return ApkInstallInput(ordered, split = ordered.size > 1)
    }

    fun isSplitBundleName(name: String): Boolean {
        val lower = name.lowercase(Locale.ROOT)
        return lower.endsWith(".apks") || lower.endsWith(".xapk")
    }

    fun isModuleZipName(name: String): Boolean = name.lowercase(Locale.ROOT).endsWith(".zip")

    private fun extractApksFromBundle(bundle: File, dir: File): List<File> {
        if (!dir.exists() && !dir.mkdirs()) {
            throw InstallInputException("Cannot create extraction directory")
        }
        val out = mutableListOf<File>()
        try {
            ZipFile(bundle).use { zip ->
                val entries = zip.entries()
                while (entries.hasMoreElements()) {
                    val entry = entries.nextElement()
                    if (entry.isDirectory) continue
                    // Flatten: only the base name is used, so entries cannot escape dir.
                    val base = File(entry.name).name
                    if (!base.lowercase(Locale.ROOT).endsWith(".apk")) continue
                    val target = File(dir, base)
                    zip.getInputStream(entry).use { input ->
                        target.outputStream().use { output -> input.copyTo(output) }
                    }
                    out.add(target)
                }
            }
        } catch (e: Exception) {
            throw InstallInputException("Cannot read split bundle " + bundle.name + ": " + e.message)
        }
        if (out.isEmpty()) throw InstallInputException("Bundle contains no .apk files: " + bundle.name)
        return out
    }

    private fun orderBaseFirst(files: List<File>): List<File> =
        files.sortedWith(
            compareBy<File> { file ->
                val lower = file.name.lowercase(Locale.ROOT)
                when {
                    lower == "base.apk" -> 0
                    !lower.startsWith("split_") && !lower.contains(".config.") -> 1
                    else -> 2
                }
            }.thenBy { it.name },
        )

    /** Session entry name for an APK (PackageInstaller requires unique names). */
    fun sessionEntryName(index: Int, file: File): String {
        val safe = file.name.replace(Regex("[^A-Za-z0-9._-]"), "_")
        return index.toString() + "-" + safe
    }

    /** Builds the install-result payload returned to Flutter and forwarded to getter. */
    fun installResultJson(
        installer: String,
        status: String,
        taskId: String? = null,
        sessionId: Int? = null,
        packageName: String? = null,
        statusCode: Int? = null,
        statusName: String? = null,
        message: String? = null,
        errorCode: String? = null,
        extra: Map<String, Any?> = emptyMap(),
    ): JSONObject {
        val json = JSONObject()
            .put("format", INSTALL_RESULT_FORMAT)
            .put("version", INSTALL_RESULT_VERSION)
            .put("installer", installer)
            .put("status", status)
            .put("ok", status == "success")
            .put("task_id", taskId ?: JSONObject.NULL)
            .put("session_id", sessionId ?: JSONObject.NULL)
            .put("package_name", packageName ?: JSONObject.NULL)
            .put("status_code", statusCode ?: JSONObject.NULL)
            .put("status_name", statusName ?: JSONObject.NULL)
            .put("message", message ?: JSONObject.NULL)
            .put("error_code", errorCode ?: JSONObject.NULL)
        for ((key, value) in extra) {
            json.put(key, value ?: JSONObject.NULL)
        }
        return json
    }

    fun sessionResultJson(
        mapped: SessionStatus,
        taskId: String?,
        sessionId: Int?,
        packageName: String?,
        message: String?,
    ): JSONObject = installResultJson(
        installer = KIND_PACKAGE_INSTALLER,
        status = mapped.outcome.wireName,
        taskId = taskId,
        sessionId = sessionId,
        packageName = packageName,
        statusCode = mapped.statusCode,
        statusName = mapped.statusName,
        message = message,
        errorCode = if (mapped.outcome == SessionOutcome.SUCCESS ||
            mapped.outcome == SessionOutcome.PENDING_USER_ACTION
        ) {
            null
        } else {
            mapped.statusName.lowercase(Locale.ROOT)
        },
    )

    /**
     * Maps a RootModulesBridge.installModule response (status: ok / failed /
     * root_unavailable / invalid_request) to an install-result payload.
     */
    fun magiskResultJson(rootResponseJson: String, taskId: String?): JSONObject {
        val root = try {
            JSONObject(rootResponseJson)
        } catch (_: Exception) {
            JSONObject().put("status", "failed").put("error", "Root installer returned invalid JSON")
        }
        val rootStatus = root.optString("status", "failed")
        val success = rootStatus == "ok"
        val error = if (root.isNull("error")) null else root.optString("error", "").ifEmpty { null }
        return installResultJson(
            installer = KIND_MAGISK_MODULE,
            status = if (success) "success" else "failure",
            taskId = taskId,
            message = error ?: if (success) "Module installed; reboot may be required" else "Module install failed",
            errorCode = if (success) null else rootStatus,
            extra = mapOf(
                "manager" to if (root.isNull("manager")) null else root.optString("manager"),
                "exit_code" to root.optInt("exit_code", -1),
                "stdout" to root.optString("stdout", "").take(MAX_LOG_CHARS),
                "stderr" to root.optString("stderr", "").take(MAX_LOG_CHARS),
                "reboot_required" to success,
            ),
        )
    }

    /** Routes a staged artifact to an installer from the getter handoff kind or file name. */
    fun inferInstallerKind(handoffKind: String?, path: String): String {
        when (handoffKind?.trim()?.lowercase(Locale.ROOT)) {
            "magisk_module" -> return KIND_MAGISK_MODULE
            "android_apk" -> return KIND_PACKAGE_INSTALLER
        }
        return if (isModuleZipName(File(path).name)) KIND_MAGISK_MODULE else KIND_PACKAGE_INSTALLER
    }

    fun mimeTypeFor(name: String): String {
        val lower = name.lowercase(Locale.ROOT)
        return when {
            lower.endsWith(".apk") -> MIME_APK
            lower.endsWith(".zip") || lower.endsWith(".apks") || lower.endsWith(".xapk") -> MIME_ZIP
            else -> MIME_OCTET
        }
    }

    /** Suggested SAF file name. */
    fun suggestedExportName(path: String, override: String?): String {
        val candidate = override?.trim()?.takeIf { it.isNotEmpty() } ?: File(path).name
        val base = File(candidate).name
        return base.ifEmpty { "download.bin" }
    }

    /**
     * What getter should record for a platform result: succeeded, failed,
     * canceled, or null when not terminal or when the user only exported/opened.
     */
    fun getterResultFor(status: String): String? = when (status) {
        "success" -> "succeeded"
        "aborted", "cancelled", "canceled" -> "canceled"
        "failure", "failed" -> "failed"
        else -> null
    }

    private const val MAX_LOG_CHARS = 8 * 1024
}
