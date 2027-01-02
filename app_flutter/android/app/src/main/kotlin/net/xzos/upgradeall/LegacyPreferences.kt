package net.xzos.upgradeall

import android.content.Context
import android.content.SharedPreferences
import java.net.URI

internal object LegacyPreferences {
    private const val MIGRATED = "legacy_preferences_v1"

    // The worker can start before the activity. Commit each marker with its own values.
    @Synchronized
    fun migrate(context: Context) {
        // Android excludes the entire old preferences file because it contains device addresses.
        val webDav = context.getSharedPreferences(DataBackupHost.PREFS_NAME, Context.MODE_PRIVATE)
        if (webDav.all.isEmpty()) {
            val previous = context.getSharedPreferences(DataBackupHost.LEGACY_PREFS_NAME, Context.MODE_PRIVATE).all
            val settings = webDavSettings(previous)
            if (settings.isNotEmpty() || previous[MIGRATED] == true) {
                val edit = webDav.edit()
                for ((key, value) in settings) edit.putString(key, value)
                if (previous[MIGRATED] == true) edit.putBoolean(MIGRATED, true)
                check(edit.commit()) { "Cannot migrate WebDAV settings" }
            }
        }
        val old by lazy { context.getSharedPreferences("${context.packageName}_preferences", Context.MODE_PRIVATE).all }
        for (name in listOf(
            BackgroundCheckPreferences.PREFS_NAME,
            InstallPreferences.PREFS_NAME,
            DataBackupHost.PREFS_NAME,
            AppPreferences.PREFS_NAME,
        )) {
            val prefs = context.getSharedPreferences(name, Context.MODE_PRIVATE)
            if (prefs.contains(MIGRATED)) continue
            if (old.isEmpty()) return
            val hasPassword = name == DataBackupHost.PREFS_NAME && HostSecretStore(context).has(WebDavLogic.PASSWORD_REF)
            val edit = prefs.edit()
            for ((key, value) in changes(name, old, prefs.all, hasPassword)) {
                when (value) {
                    is Boolean -> edit.putBoolean(key, value)
                    is Int -> edit.putInt(key, value)
                    is String -> edit.putString(key, value)
                }
            }
            check(edit.putBoolean(MIGRATED, true).commit()) { "Cannot save migrated settings" }
        }
    }

    fun webDavSettings(previous: Map<String, *>): Map<String, String> = buildMap {
        for (key in listOf("webdav_url", "webdav_path", "webdav_filename", "webdav_username")) {
            (previous[key] as? String)?.let { put(key, it) }
        }
    }

    fun changes(
        name: String,
        old: Map<String, *>,
        current: Map<String, *>,
        hasPassword: Boolean,
    ): Map<String, Any> = buildMap<String, Any> {
        when (name) {
            BackgroundCheckPreferences.PREFS_NAME -> {
                // In the old app auto_start_update controlled Home, not the alarm.
                val hours = old["background_sync_time"] as? Int ?: return@buildMap
                if (hours <= BackgroundCheckConfig.MAX_INTERVAL_HOURS) {
                    put("auto_start_update", hours > 0)
                    if (hours > 0) put("background_sync_time", hours)
                }
            }
            InstallPreferences.PREFS_NAME -> {
                val method = old[InstallPreferences.KEY_INSTALLER]
                if (method is String && method in listOf("System", "Root", "Shizuku")) {
                    put(InstallPreferences.KEY_INSTALLER, PrivilegedInstallLogic.normalizeInstallerMethod(method))
                }
                (old[InstallPreferences.KEY_AUTO_DELETE] as? Boolean)?.let { put(InstallPreferences.KEY_AUTO_DELETE, it) }
            }
            AppPreferences.PREFS_NAME -> {
                if (old["locale_custom"] != true) return@buildMap
                val code = old["language_locale_code"] as? String ?: return@buildMap
                AppPreferences.normalizeLocaleCode(code)?.let { put("locale", it) }
            }
            DataBackupHost.PREFS_NAME -> {
                if (hasPassword) return@buildMap
                val url = (old["webdav_url"] as? String)?.trim() ?: return@buildMap
                val path = (old["webdav_path"] as? String)?.trim()
                val user = (old["webdav_username"] as? String)?.trim()
                if ("webdav_url" in current && current["webdav_url"] != url) return@buildMap
                if ("webdav_username" in current && current["webdav_username"] != user) return@buildMap
                val uri = runCatching { URI(url) }.getOrNull() ?: return@buildMap
                if (uri.rawUserInfo != null || uri.rawQuery != null || uri.rawFragment != null) return@buildMap
                if (path != null && path.any { it in "?#:" }) return@buildMap
                if (runCatching { WebDavLogic.buildUrl(url, path) }.isFailure) return@buildMap
                put("webdav_url", url)
                if (path != null) put("webdav_path", path)
                if (user != null) put("webdav_username", user)
            }
        }
    }.filterKeys { it !in current }
}

internal object AppPreferences {
    const val PREFS_NAME = "upgradeall_appearance"

    fun read(prefs: SharedPreferences): Map<String, *> = prefs.all.filter { (key, value) -> valid(key, value) }

    fun save(prefs: SharedPreferences, args: Map<*, *>) {
        val edit = prefs.edit()
        for ((key, value) in args) {
            require(key is String && valid(key, value)) { "Invalid appearance preference" }
            when (value) {
                is String -> edit.putString(key, value)
                is Boolean -> edit.putBoolean(key, value)
                is Float -> edit.putFloat(key, value)
                is Double -> edit.putFloat(key, value.toFloat())
                is Int -> edit.putFloat(key, value.toFloat())
            }
        }
        edit.apply()
    }

    private val supportedLocales = setOf(
        "en", "zh", "zh_Hant", "cs", "de", "es", "fr", "id",
        "it", "pt", "pt_BR", "ru", "ta", "th", "tr", "uk",
    )

    /**
     * Maps a stored or legacy language code (`zh-TW`, `pt-BR`, `in`, `de-DE`, ...)
     * to the canonical code used by the Flutter UI, or null if unsupported.
     */
    fun normalizeLocaleCode(raw: String): String? {
        val parts = raw.trim().replace('-', '_').split('_').filter { it.isNotEmpty() }
        if (parts.isEmpty()) return null
        val language = parts.first().lowercase().let { if (it == "in") "id" else it }
        val rest = parts.drop(1).map { it.lowercase() }
        if (language == "zh") {
            val hans = "hans" in rest
            val traditional = "hant" in rest || (!hans && rest.any { it in setOf("tw", "hk", "mo") })
            return if (traditional) "zh_Hant" else "zh"
        }
        if (language == "pt") return if ("br" in rest) "pt_BR" else "pt"
        return language.takeIf { it in supportedLocales }
    }

    private fun valid(key: String, value: Any?): Boolean = when (key) {
        "locale" -> value == "system" || (value is String && value in supportedLocales)
        "themeMode" -> value == "system" || value == "light" || value == "dark"
        "useDynamicColor" -> value is Boolean
        // Dragged pane widths; 0 means "use the default".
        "sidebarWidth", "libraryListWidth" ->
            value is Number && value.toDouble().let { it.isFinite() && it >= 0.0 && it <= 10000.0 }
        // Discover list orders: comma-separated source ids.
        "discoverOrder.groups", "discoverOrder.appStores", "discoverOrder.codeHosting" ->
            value is String && value.length <= 4000
        else -> false
    }
}
