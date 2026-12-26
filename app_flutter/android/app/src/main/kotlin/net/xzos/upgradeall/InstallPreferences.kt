package net.xzos.upgradeall

import android.content.Context
import java.io.File
import org.json.JSONObject

/**
 * Persisted installer preferences (legacy keys `install_apk_api` and
 * `auto_delete_file`) in app-private SharedPreferences, plus staged artifact
 * cleanup after a verified successful install.
 */
class InstallPreferences(context: Context) {
    private val appContext: Context = context.applicationContext
    private val prefs = appContext.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

    fun installerMethod(): String =
        PrivilegedInstallLogic.normalizeInstallerMethod(prefs.getString(KEY_INSTALLER, null))

    fun autoDeleteStagedArtifact(): Boolean = prefs.getBoolean(KEY_AUTO_DELETE, false)

    fun update(installerMethod: String?, autoDelete: Boolean?): JSONObject {
        val editor = prefs.edit()
        if (installerMethod != null) {
            editor.putString(KEY_INSTALLER, PrivilegedInstallLogic.normalizeInstallerMethod(installerMethod))
        }
        if (autoDelete != null) {
            editor.putBoolean(KEY_AUTO_DELETE, autoDelete)
        }
        editor.apply()
        return toJson()
    }

    fun toJson(): JSONObject = JSONObject()
        .put("installer_method", installerMethod())
        .put("auto_delete_staged_artifact", autoDeleteStagedArtifact())

    /**
     * Adds `staged_cleanup` to a successful install [result] and deletes the
     * staged files when auto-delete is enabled. Never changes the install status.
     */
    fun cleanupAfterInstall(result: JSONObject, stagedPaths: List<String>): JSONObject {
        if (result.optString("status") != "success") return result
        if (!autoDeleteStagedArtifact()) {
            result.put("staged_cleanup", JSONObject().put("enabled", false))
            return result
        }
        val roots = PrivilegedInstallLogic.stagingRoots(File(appContext.filesDir, "getter"))
        val outcomes = stagedPaths.map { PrivilegedInstallLogic.deleteStagedArtifact(it, roots).toJson() }
        result.put(
            "staged_cleanup",
            JSONObject()
                .put("enabled", true)
                .put("deleted", outcomes.isNotEmpty() && outcomes.all { it.optBoolean("deleted") })
                .put("files", org.json.JSONArray(outcomes)),
        )
        return result
    }

    companion object {
        const val PREFS_NAME: String = "upgradeall_install_preferences"
        const val KEY_INSTALLER: String = "install_apk_api"
        const val KEY_AUTO_DELETE: String = "auto_delete_file"
    }
}
