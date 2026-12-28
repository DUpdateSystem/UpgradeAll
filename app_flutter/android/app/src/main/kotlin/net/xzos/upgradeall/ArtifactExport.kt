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
