package net.xzos.upgradeall

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class LegacyPreferencesTest {
    private fun changes(
        name: String,
        old: Map<String, Any>,
        current: Map<String, Any> = emptyMap(),
        hasPassword: Boolean = false,
    ) = LegacyPreferences.changes(name, old, current, hasPassword)

    @Test
    fun typedUpgradeSnapshotKeepsChineseAndSchedulesHourlyWithoutEnablingAutoInstall() {
        val old = mapOf(
            "auto_start_update" to false,
            "background_sync_time" to 1,
            "auto_install" to false,
            "install_apk_api" to "System",
            "locale_custom" to true,
            "language_locale_code" to "zh-CN",
        )
        assertEquals(
            mapOf("auto_start_update" to true, "background_sync_time" to 1),
            changes(BackgroundCheckPreferences.PREFS_NAME, old),
        )
        assertEquals(mapOf("install_apk_api" to "system"), changes(InstallPreferences.PREFS_NAME, old))
        assertEquals(mapOf("locale" to "zh"), changes(AppPreferences.PREFS_NAME, old))
        assertTrue(changes(DataBackupHost.PREFS_NAME, old).isEmpty())
    }

    @Test
    fun periodicChecksDependOnHoursNotTheOldHomeScreenSwitch() {
        val name = BackgroundCheckPreferences.PREFS_NAME
        val old = mapOf("auto_start_update" to false, "background_sync_time" to 1)
        val enabled = mapOf("auto_start_update" to true, "background_sync_time" to 1)
        assertEquals(enabled, changes(name, old))
        val zero = mapOf("auto_start_update" to true, "background_sync_time" to 0)
        assertEquals(mapOf("auto_start_update" to false), changes(name, zero))
        assertEquals(mapOf("auto_start_update" to false), changes(name, mapOf("background_sync_time" to -1)))
        assertTrue(changes(name, mapOf("auto_start_update" to false)).isEmpty())
        assertTrue(changes(name, zero, mapOf("auto_start_update" to true)).isEmpty())
        assertEquals(mapOf("background_sync_time" to 1), changes(name, old, mapOf("auto_start_update" to false)))
        assertTrue(changes(name, old, enabled).isEmpty())
        assertTrue(changes(name, mapOf("auto_start_update" to "false", "background_sync_time" to 999)).isEmpty())
    }

    @Test
    fun importsOnlyExplicitInstallerAndCleanupChoices() {
        val name = InstallPreferences.PREFS_NAME
        for (method in listOf("Root", "Shizuku", "System")) {
            val old = mapOf("install_apk_api" to method, "auto_delete_file" to false, "auto_install" to true)
            assertEquals(mapOf("install_apk_api" to method.lowercase(), "auto_delete_file" to false), changes(name, old))
            assertTrue(changes(name, old, mapOf("install_apk_api" to "system", "auto_delete_file" to true)).isEmpty())
        }
        assertTrue(changes(name, mapOf("install_apk_api" to "unknown", "auto_delete_file" to 1)).isEmpty())
    }

    @Test
    fun importsOnlyEnabledSupportedLocalesAndRespectsReturnToSystem() {
        val name = AppPreferences.PREFS_NAME
        val old = mapOf("locale_custom" to true, "language_locale_code" to "zh_CN")
        assertEquals(mapOf("locale" to "zh"), changes(name, old))
        assertEquals(mapOf("locale" to "en"), changes(name, old + ("language_locale_code" to "en-US")))
        assertTrue(changes(name, old, mapOf("locale" to "system")).isEmpty())
        assertTrue(changes(name, old + ("locale_custom" to false)).isEmpty())
        assertEquals(mapOf("locale" to "fr"), changes(name, old + ("language_locale_code" to "fr")))
        assertEquals(mapOf("locale" to "de"), changes(name, old + ("language_locale_code" to "de-DE")))
        assertEquals(mapOf("locale" to "zh_Hant"), changes(name, old + ("language_locale_code" to "zh-TW")))
        assertEquals(mapOf("locale" to "zh"), changes(name, old + ("language_locale_code" to "zh-Hans-TW")))
        assertEquals(mapOf("locale" to "pt_BR"), changes(name, old + ("language_locale_code" to "pt-BR")))
        assertEquals(mapOf("locale" to "pt"), changes(name, old + ("language_locale_code" to "pt-PT")))
        assertEquals(mapOf("locale" to "id"), changes(name, old + ("language_locale_code" to "in")))
        assertTrue(changes(name, old + ("language_locale_code" to "xx")).isEmpty())
    }

    @Test
    fun onlyWebDavSettingsMoveToTheBackupEligibleFile() {
        val settings = mapOf(
            "webdav_url" to "https://dav.example.org/",
            "webdav_username" to "user",
            "webdav_path" to "backups",
            "webdav_filename" to "personal.json",
        )
        val local = settings + mapOf("remote_devices" to "old devices", "webdav_password" to "old secret")
        assertEquals(settings, LegacyPreferences.webDavSettings(local))
        assertEquals("upgradeall_data_backup", DataBackupHost.LEGACY_PREFS_NAME)
    }

    @Test
    fun migrationReadPreservesTheOriginalInputWithoutCheckingTokens() {
        val valid = """{"id":"pc","name":"Desk","endpoint":"bad address"}"""
        for (raw in listOf("[/* damaged */]", "broken", "[]junk", "[$valid]", "[]")) {
            val result = legacyDevicesJson(raw, migration = true) { error("unexpected token lookup") }
            assertEquals(raw, result.getString("devices_json"))
        }
        val rollback = legacyDevicesJson("[$valid]", migration = false) { it == "pc" }
        assertTrue(rollback.getJSONArray("devices").getJSONObject(0).getBoolean("has_token"))
    }

    @Test
    fun neverMixesWebDavAccountsOrCopiesCredentials() {
        val name = DataBackupHost.PREFS_NAME
        val server = "https://dav.example.org/"
        val safe = mapOf("webdav_url" to server, "webdav_path" to "/backup", "webdav_username" to "user")
        val old = safe + mapOf("webdav_password" to "ignored", "other" to true)
        assertEquals(safe, changes(name, old))
        assertTrue(changes(name, old, hasPassword = true).isEmpty())
        assertTrue(changes(name, old, mapOf("webdav_url" to "https://new.example.org")).isEmpty())
        assertTrue(changes(name, old, mapOf("webdav_username" to "another")).isEmpty())
        assertEquals(mapOf("webdav_username" to "user"), changes(name, old, mapOf("webdav_url" to server, "webdav_path" to "")))
        for (url in listOf("bad", "https://user@dav.example.org", "$server?token=x", "$server#fragment")) {
            assertTrue(changes(name, old + ("webdav_url" to url)).isEmpty())
        }
    }
}
