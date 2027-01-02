package net.xzos.upgradeall

import android.content.Context
import android.content.Intent
import android.net.Uri
import org.json.JSONArray
import org.json.JSONObject

/**
 * Settings → Data host support: SAF document export/import for backup bundles,
 * non-secret WebDAV settings, and the persisted remote getter device list.
 * The WebDAV password lives in [HostSecretStore] under [WebDavLogic.PASSWORD_REF].
 */
class DataBackupHost(context: Context, private val secretStore: HostSecretStore) {
    private val appContext = context.applicationContext
    private val prefs = appContext.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
    private val legacyPrefs get() = appContext.getSharedPreferences(LEGACY_PREFS_NAME, Context.MODE_PRIVATE)

    fun createExportIntent(suggestedName: String?): Intent =
        Intent(Intent.ACTION_CREATE_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("application/json")
            .putExtra(
                Intent.EXTRA_TITLE,
                suggestedName?.takeIf { it.isNotBlank() } ?: WebDavLogic.DEFAULT_FILENAME,
            )

    fun createImportIntent(): Intent =
        Intent(Intent.ACTION_OPEN_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("*/*")

    fun writeDocument(uri: Uri, content: String): JSONObject = try {
        val bytes = content.toByteArray(Charsets.UTF_8)
        val output = appContext.contentResolver.openOutputStream(uri, "wt")
            ?: throw IllegalStateException("Cannot open the selected document")
        output.use {
            it.write(bytes)
            it.flush()
        }
        documentResult("success", "Backup saved.", mapOf("bytes" to bytes.size))
    } catch (e: Exception) {
        documentResult("failure", e.message ?: "Could not save the backup.", errorCode = "export_failed")
    }

    fun readDocument(uri: Uri): JSONObject = try {
        val input = appContext.contentResolver.openInputStream(uri)
            ?: throw IllegalStateException("Cannot open the selected document")
        val out = java.io.ByteArrayOutputStream()
        input.use { stream ->
            val buffer = ByteArray(16 * 1024)
            while (true) {
                val n = stream.read(buffer)
                if (n < 0) break
                if (out.size() + n > WebDavLogic.MAX_DOWNLOAD_BYTES) {
                    throw IllegalStateException("The backup file is too large.")
                }
                out.write(buffer, 0, n)
            }
        }
        documentResult(
            "success",
            "Backup file opened.",
            mapOf("content" to String(out.toByteArray(), Charsets.UTF_8)),
        )
    } catch (e: Exception) {
        documentResult("failure", e.message ?: "Could not read the backup file.", errorCode = "import_failed")
    }

    fun documentResult(
        status: String,
        message: String,
        extra: Map<String, Any?> = emptyMap(),
        errorCode: String? = null,
    ): JSONObject {
        val json = JSONObject()
            .put("ok", status == "success")
            .put("status", status)
            .put("message", message)
        if (errorCode != null) json.put("error_code", errorCode)
        for ((k, v) in extra) json.put(k, v ?: JSONObject.NULL)
        return json
    }

    // ---- WebDAV settings -------------------------------------------------

    fun webdavConfigJson(): JSONObject = JSONObject()
        .put("available", true)
        .put("url", prefs.getString(KEY_WEBDAV_URL, "").orEmpty())
        .put("path", prefs.getString(KEY_WEBDAV_PATH, "").orEmpty())
        .put("filename", prefs.getString(KEY_WEBDAV_FILENAME, WebDavLogic.DEFAULT_FILENAME).orEmpty())
        .put("username", prefs.getString(KEY_WEBDAV_USERNAME, "").orEmpty())
        .put("has_password", hasPassword())

    private fun hasPassword(): Boolean = try {
        secretStore.has(WebDavLogic.PASSWORD_REF)
    } catch (_: Exception) {
        false
    }

    private fun password(): String? = try {
        secretStore.get(WebDavLogic.PASSWORD_REF)
    } catch (_: Exception) {
        null
    }

    /**
     * Saves settings. A missing `password` key keeps the stored password, an
     * empty string clears it, any other value replaces it.
     */
    fun setWebdavConfig(args: Map<*, *>): JSONObject {
        val edit = prefs.edit()
        (args["url"] as? String)?.let { edit.putString(KEY_WEBDAV_URL, it.trim()) }
        (args["path"] as? String)?.let { edit.putString(KEY_WEBDAV_PATH, it.trim()) }
        (args["filename"] as? String)?.let {
            edit.putString(KEY_WEBDAV_FILENAME, WebDavLogic.normalizeFilename(it))
        }
        (args["username"] as? String)?.let { edit.putString(KEY_WEBDAV_USERNAME, it.trim()) }
        edit.apply()
        if (args.containsKey("password")) {
            val password = args["password"] as? String
            if (password != null) {
                if (password.isEmpty()) {
                    secretStore.delete(WebDavLogic.PASSWORD_REF)
                } else {
                    secretStore.put(WebDavLogic.PASSWORD_REF, password)
                }
            }
        }
        return webdavConfigJson()
    }

    private fun url() = prefs.getString(KEY_WEBDAV_URL, "").orEmpty()
    private fun path() = prefs.getString(KEY_WEBDAV_PATH, "").orEmpty()
    private fun storedFilename() =
        prefs.getString(KEY_WEBDAV_FILENAME, WebDavLogic.DEFAULT_FILENAME).orEmpty()
    private fun username() = prefs.getString(KEY_WEBDAV_USERNAME, "").orEmpty()

    private fun notConfigured(): JSONObject? =
        if (url().isBlank()) {
            WebDavLogic.result(false, "Set the WebDAV server URL first.", errorCode = "not_configured")
        } else {
            null
        }

    fun webdavTest(): JSONObject =
        notConfigured() ?: WebDavLogic.test(url(), path(), username(), password())

    fun webdavList(): JSONObject =
        notConfigured() ?: WebDavLogic.list(url(), path(), username(), password())

    fun webdavUpload(args: Map<*, *>): JSONObject {
        notConfigured()?.let { return it }
        val content = args["content"] as? String
            ?: return WebDavLogic.result(false, "Nothing to upload.", errorCode = "invalid_argument")
        val filename = (args["filename"] as? String)?.takeIf { it.isNotBlank() } ?: storedFilename()
        return WebDavLogic.upload(url(), path(), filename, username(), password(), content)
    }

    fun webdavDownload(args: Map<*, *>): JSONObject {
        notConfigured()?.let { return it }
        val filename = (args["filename"] as? String)?.takeIf { it.isNotBlank() } ?: storedFilename()
        return WebDavLogic.download(url(), path(), filename, username(), password())
    }

    // ---- Remote devices --------------------------------------------------

    fun remoteDevicesJson(migration: Boolean = false): JSONObject {
        val stored = legacyPrefs.getString(KEY_REMOTE_DEVICES, "[]").orEmpty()
        return legacyDevicesJson(stored, migration) { id ->
            try {
                secretStore.has(WebDavLogic.tokenRef(id))
            } catch (_: Exception) {
                false
            }
        }
    }

    fun saveRemoteDevices(args: Map<*, *>): JSONObject {
        val raw = args["devices"] as? String ?: "[]"
        val array = try {
            JSONArray(raw)
        } catch (_: Exception) {
            return JSONObject().put("ok", false).put("error_code", "invalid_argument")
        }
        val clean = JSONArray()
        for (i in 0 until array.length()) {
            val item = array.optJSONObject(i) ?: continue
            val id = item.optString("id")
            if (id.isEmpty()) continue
            clean.put(
                JSONObject()
                    .put("id", id)
                    .put("name", item.optString("name"))
                    .put("endpoint", item.optString("endpoint")),
            )
        }
        legacyPrefs.edit().putString(KEY_REMOTE_DEVICES, clean.toString()).apply()
        return JSONObject().put("ok", true)
    }

    companion object {
        const val PREFS_NAME: String = "upgradeall_webdav"
        const val LEGACY_PREFS_NAME: String = "upgradeall_data_backup"
        private const val KEY_WEBDAV_URL = "webdav_url"
        private const val KEY_WEBDAV_PATH = "webdav_path"
        private const val KEY_WEBDAV_FILENAME = "webdav_filename"
        private const val KEY_WEBDAV_USERNAME = "webdav_username"
        private const val KEY_REMOTE_DEVICES = "remote_devices"
    }
}

internal fun legacyDevicesJson(stored: String, migration: Boolean, hasToken: (String) -> Boolean): JSONObject {
    // Android's JSONArray accepts comments. Let Dart strictly decode the original list before import.
    if (migration) return JSONObject().put("ok", true).put("devices_json", stored)
    val array = try {
        JSONArray(stored)
    } catch (_: Exception) {
        JSONArray()
    }
    val out = JSONArray()
    for (i in 0 until array.length()) {
        val item = array.optJSONObject(i) ?: continue
        val id = item.optString("id")
        if (id.isEmpty()) continue
        out.put(
            JSONObject()
                .put("id", id)
                .put("name", item.optString("name"))
                .put("endpoint", item.optString("endpoint"))
                .put("has_token", hasToken(id)),
        )
    }
    return JSONObject().put("ok", true).put("available", true).put("devices", out)
}
