package net.xzos.upgradeall

import android.content.Context
import android.content.Intent
import android.net.Uri
import androidx.core.content.FileProvider
import java.io.File
import org.json.JSONObject

/**
 * Gap #11: SAF export (ACTION_CREATE_DOCUMENT) and external open through a
 * FileProvider content URI. Activity launches live in [MainActivity]; this
 * object holds the pure file/URI work.
 */
object ArtifactExport {
    fun fileProviderAuthority(context: Context): String = context.packageName + ".fileprovider"

    fun validateSource(path: String): File {
        val file = File(path.trim())
        if (path.isBlank() || !file.exists() || !file.isFile) {
            throw IllegalArgumentException("File does not exist: " + path)
        }
        return file
    }

    /**
     * Checks a downloaded file before saving it or opening it with another app.
     * Only definite mismatches block: the file no longer has the recorded
     * SHA-256, or the APK belongs to a different package. Missing files and
     * other problems are left to the existing save/open handling.
     */
    fun verifyForExport(
        context: Context,
        sourcePath: String,
        expectedSha256: String?,
        expectedPackageName: String?,
    ): JSONObject {
        val source = File(sourcePath.trim())
        val ok = InstallLogic.installResultJson(installer = "export_check", status = "success")
        if (sourcePath.isBlank() || !source.isFile) return ok
        val expectedHash = expectedSha256?.trim()?.lowercase().orEmpty()
        if (expectedHash.length == 64) {
            val digest = java.security.MessageDigest.getInstance("SHA-256")
            source.inputStream().use { input ->
                val buffer = ByteArray(64 * 1024)
                while (true) {
                    val read = input.read(buffer)
                    if (read < 0) break
                    digest.update(buffer, 0, read)
                }
            }
            val actual = digest.digest().joinToString("") { "%02x".format(it.toInt() and 0xff) }
            if (actual != expectedHash) {
                return InstallLogic.installResultJson(
                    installer = "export_check",
                    status = "failure",
                    message = "The downloaded file failed verification.",
                    errorCode = "artifact.sha256_mismatch",
                )
            }
        }
        val expectedPackage = expectedPackageName?.trim().orEmpty()
        if (expectedPackage.isNotEmpty()) {
            val extractDir = File(context.cacheDir, "export-check/" + java.util.UUID.randomUUID())
            try {
                val input = InstallLogic.resolveApkInputs(listOf(source.path), extractDir)
                val failure = verifyApkPackageName(
                    context = context,
                    files = input.files,
                    expectedPackageName = expectedPackage,
                    installer = "export_check",
                    taskId = null,
                )
                if (failure != null && failure.optString("error_code") == "package_name_mismatch") {
                    return failure
                }
            } catch (_: IllegalArgumentException) {
                // Not a readable APK; keep the existing save/open behavior.
            } catch (_: java.io.IOException) {
                // Keep the existing save/open behavior.
            } finally {
                extractDir.deleteRecursively()
            }
        }
        return ok
    }

    fun createDocumentIntent(sourcePath: String, suggestedName: String?, mimeType: String?): Intent {
        val file = validateSource(sourcePath)
        val mime = mimeType?.takeIf { it.isNotBlank() } ?: InstallLogic.mimeTypeFor(file.name)
        return Intent(Intent.ACTION_CREATE_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType(mime)
            .putExtra(Intent.EXTRA_TITLE, InstallLogic.suggestedExportName(sourcePath, suggestedName))
    }

    /** Copies [sourcePath] into the SAF document [destination]. */
    fun copyToDocument(context: Context, sourcePath: String, destination: Uri): JSONObject {
        val source = validateSource(sourcePath)
        var copied = 0L
        context.contentResolver.openOutputStream(destination, "wt").use { output ->
            if (output == null) throw IllegalStateException("Cannot open destination document")
            source.inputStream().use { input -> copied = input.copyTo(output) }
            output.flush()
        }
        return InstallLogic.installResultJson(
            installer = "saf_export",
            status = "success",
            message = "Saved " + source.name,
            extra = mapOf("uri" to destination.toString(), "bytes" to copied),
        )
    }

    fun exportCancelledJson(): JSONObject = InstallLogic.installResultJson(
        installer = "saf_export",
        status = "cancelled",
        message = "Export cancelled",
    )

    /** Opens the staged file with an external app (package installer, file manager, root manager). */
    fun openExternal(context: Context, sourcePath: String, mimeType: String?): JSONObject {
        val source = validateSource(sourcePath)
        val uri = FileProvider.getUriForFile(context, fileProviderAuthority(context), source)
        val mime = mimeType?.takeIf { it.isNotBlank() } ?: InstallLogic.mimeTypeFor(source.name)
        val intent = Intent(Intent.ACTION_VIEW)
            .setDataAndType(uri, mime)
            .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK)
        return try {
            context.startActivity(intent)
            InstallLogic.installResultJson(
                installer = "external_open",
                status = "handed_off",
                message = "Opened " + source.name + " with an external app",
                extra = mapOf("uri" to uri.toString()),
            )
        } catch (e: Exception) {
            InstallLogic.installResultJson(
                installer = "external_open",
                status = "failure",
                message = e.message ?: "No app can open this file",
                errorCode = "no_handler",
            )
        }
    }
}
