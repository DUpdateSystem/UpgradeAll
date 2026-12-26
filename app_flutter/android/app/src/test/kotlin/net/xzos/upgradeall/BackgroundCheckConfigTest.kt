package net.xzos.upgradeall

import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Assert.fail
import org.junit.Test

class BackgroundCheckConfigTest {
    @Test
    fun defaultsFollowLegacyBackgroundSyncSettings() {
        val config = BackgroundCheckConfig()
        assertTrue(config.enabled)
        assertEquals(18, config.intervalHours)
        assertFalse(config.wifiOnly)
        assertFalse(config.chargingOnly)
        assertTrue(config.requireBatteryNotLow)
        assertTrue(config.notifyUpdates)
        assertEquals(18L * 60L, config.intervalMinutes)
    }

    @Test
    fun periodicIntervalNeverGoesBelowFifteenMinutes() {
        assertEquals(15L, BackgroundCheckConfig.MIN_PERIODIC_MINUTES)
        assertTrue(BackgroundCheckConfig(intervalHours = 1).intervalMinutes >= 15L)
    }

    @Test
    fun partialUpdateKeepsUnspecifiedValues() {
        val base = BackgroundCheckConfig(enabled = true, intervalHours = 12, wifiOnly = true)
        val next = base.merged(mapOf("enabled" to false, "interval_hours" to null))
        assertFalse(next.enabled)
        assertEquals(12, next.intervalHours)
        assertTrue(next.wifiOnly)
        val cleared = base.merged(mapOf("wifi_only" to JSONObject.NULL, "charging_only" to true))
        assertTrue(cleared.wifiOnly)
        assertTrue(cleared.chargingOnly)
    }

    @Test
    fun acceptsNumericIntervalsFromChannel() {
        assertEquals(6, BackgroundCheckConfig().merged(mapOf("interval_hours" to 6)).intervalHours)
        assertEquals(24, BackgroundCheckConfig().merged(mapOf("interval_hours" to 24L)).intervalHours)
        assertEquals(48, BackgroundCheckConfig().merged(mapOf("interval_hours" to 48.0)).intervalHours)
        assertEquals(1, BackgroundCheckConfig().merged(mapOf("interval_hours" to 1)).intervalHours)
    }

    @Test
    fun rejectsInvalidIntervalsAndTypes() {
        for (bad in listOf<Any>(0, -3, 169, 6.5, "soon")) {
            try {
                BackgroundCheckConfig().merged(mapOf("interval_hours" to bad))
                fail("expected rejection of $bad")
            } catch (e: IllegalArgumentException) {
                assertTrue(e.message!!.contains("interval_hours"))
            }
        }
        try {
            BackgroundCheckConfig().merged(mapOf("enabled" to "yes"))
            fail("expected rejection of non-boolean enabled")
        } catch (e: IllegalArgumentException) {
            assertTrue(e.message!!.contains("enabled"))
        }
    }

    @Test
    fun storedIntervalFallsBackWhenOutOfRange() {
        assertEquals(18, BackgroundCheckConfig.normalizeStoredInterval(0))
        assertEquals(18, BackgroundCheckConfig.normalizeStoredInterval(500))
        assertEquals(6, BackgroundCheckConfig.normalizeStoredInterval(6))
    }

    @Test
    fun jsonUsesSnakeCaseKeysAndListsIntervalOptions() {
        val json = BackgroundCheckConfig(wifiOnly = true).toJson()
        assertTrue(json.getBoolean("enabled"))
        assertEquals(18, json.getInt("interval_hours"))
        assertTrue(json.getBoolean("wifi_only"))
        assertEquals(6, json.getJSONArray("interval_options_hours").getInt(0))
    }
}

class BackgroundCheckLogicTest {
    private val startup = """
        {"ok":true,"command":"startup","data":{"apps":[
          {"package_id":"android/org.fdroid.fdroid","name":"F-Droid","installed_version":"1.0","pin_version":null,"repository_id":"official"},
          {"package_id":"android/com.example.app","name":null,"installed_version":null}
        ]}}
    """.trimIndent()

    @Test
    fun parsesStartupTargets() {
        val targets = BackgroundCheckLogic.parseStartupTargets(startup)
        assertEquals(2, targets.size)
        assertEquals("android/org.fdroid.fdroid", targets[0].packageId)
        assertEquals("official", targets[0].repositoryId)
        assertNull(targets[0].pinVersion)
        assertEquals("F-Droid", BackgroundCheckLogic.displayName(targets[0]))
        assertEquals("com.example.app", BackgroundCheckLogic.displayName(targets[1]))
    }

    @Test
    fun startupErrorEnvelopeThrows() {
        try {
            BackgroundCheckLogic.parseStartupTargets("""{"ok":false,"error":{"message":"boom"}}""")
            fail("expected error")
        } catch (e: IllegalStateException) {
            assertEquals("boom", e.message)
        }
    }

    @Test
    fun buildsRuntimeUpdateCheckRequest() {
        val target = BackgroundCheckLogic.parseStartupTargets(startup)[0]
        val request = JSONObject(BackgroundCheckLogic.updateCheckRequest("/data/getter", target))
        assertEquals("/data/getter", request.getString("data_dir"))
        assertEquals("update_check_package_issue_action", request.getString("operation"))
        val payload = request.getJSONObject("payload")
        assertEquals("android/org.fdroid.fdroid", payload.getString("package_id"))
        assertEquals("1.0", payload.getString("installed_version"))
        assertFalse(payload.has("pin_version"))
    }

    @Test
    fun detectsAvailableUpdates() {
        assertTrue(
            BackgroundCheckLogic.isUpdateAvailable(
                """{"ok":true,"data":{"update":{"status":"update_available"}}}""",
            ),
        )
        assertFalse(
            BackgroundCheckLogic.isUpdateAvailable(
                """{"ok":true,"data":{"update":{"status":"up_to_date"}}}""",
            ),
        )
        try {
            BackgroundCheckLogic.isUpdateAvailable("""{"ok":false,"error":{"message":"provider down"}}""")
            fail("expected error")
        } catch (e: IllegalStateException) {
            assertEquals("provider down", e.message)
        }
    }

    @Test
    fun retriesOnlyWhenEveryCheckFailed() {
        assertTrue(BackgroundCheckSummary(0, 2, emptyList()).shouldRetry)
        assertFalse(BackgroundCheckSummary(1, 2, emptyList()).shouldRetry)
        assertFalse(BackgroundCheckSummary(0, 0, emptyList()).shouldRetry)
        val json = BackgroundCheckSummary(2, 0, listOf("a/b" to "B")).toJson()
        assertEquals(1, json.getInt("update_count"))
        assertEquals("B", json.getJSONArray("updates").getJSONObject(0).getString("name"))
    }

    @Test
    fun parsesForegroundTaskState() {
        val state = ForegroundTaskState.fromArgs(
            mapOf("active_count" to 2, "percent" to 140, "labels" to listOf("A", "", 3)),
        )
        assertEquals(2, state.activeCount)
        assertEquals(100, state.percent)
        assertEquals(listOf("A"), state.labels)
        assertTrue(state.running)
        assertFalse(ForegroundTaskState.fromArgs(emptyMap<String, Any?>()).running)
    }
}

class UpdateNotificationFormatterTest {
    @Test
    fun titlesUseSingularAndPlural() {
        assertEquals("1 update available", UpdateNotificationFormatter.updatesTitle(1))
        assertEquals("3 updates available", UpdateNotificationFormatter.updatesTitle(3))
        assertEquals("1 download or install in progress", UpdateNotificationFormatter.downloadTitle(1))
        assertEquals("2 downloads or installs in progress", UpdateNotificationFormatter.downloadTitle(2))
    }

    @Test
    fun bodyListsTopNamesAndRemainingCount() {
        assertEquals("A, B", UpdateNotificationFormatter.updatesBody(listOf("A", "B")))
        assertEquals("A, B, C and 2 more", UpdateNotificationFormatter.updatesBody(listOf("A", "B", "C", "D", "E")))
        assertEquals("", UpdateNotificationFormatter.updatesBody(emptyList()))
    }

    @Test
    fun overallPercentSumsKnownSizes() {
        assertEquals(50, UpdateNotificationFormatter.overallPercent(listOf(50L to 100L, 50L to 100L)))
        assertEquals(100, UpdateNotificationFormatter.overallPercent(listOf(150L to 100L)))
        assertNull(UpdateNotificationFormatter.overallPercent(listOf(10L to null)))
        assertNull(UpdateNotificationFormatter.overallPercent(emptyList()))
    }
}
