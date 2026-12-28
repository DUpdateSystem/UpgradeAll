package net.xzos.upgradeall

import org.json.JSONArray
import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Test

class PlayBridgeResponseMapperTest {
    @Test
    fun parsesReleaseRequestWithOptionalFields() {
        val parsed = PlayBridgeResponseMapper.parseReleaseRequest(
            JSONObject()
                .put("package_name", "org.fdroid.fdroid")
                .put("endpoint_id", "google_play")
                .put("locale", "zh-CN")
                .toString(),
        )
        assertEquals("org.fdroid.fdroid", parsed.packageName)
        assertEquals("google_play", parsed.endpointId)
        assertEquals("zh-CN", parsed.locale)
    }

    @Test
    fun mapsAndOrdersDeliveryArtifactsAndDropsInvalidEntries() {
        val clientJson = JSONObject()
            .put("ok", true)
            .put("title", "Demo")
            .put("version_name", "2.1.0")
            .put("version_code", 210L)
            .put(
                "artifacts",
                JSONArray()
                    .put(JSONObject().put("name", "patch.obb").put("url", "https://e/p").put("file_type", "patch"))
                    .put(JSONObject().put("name", "split.apk").put("url", "https://e/s").put("file_type", "split"))
                    .put(JSONObject().put("name", "").put("url", "https://e/bad").put("file_type", "split"))
                    .put(JSONObject().put("name", "main.obb").put("url", "https://e/o").put("file_type", "obb"))
                    .put(JSONObject().put("name", "base.apk").put("url", "https://e/b").put("file_type", "base").put("size", 99L).put("sha256", "deadbeef"))
                    .put(JSONObject().put("name", "base.apk").put("url", "https://e/dup").put("file_type", "base")),
            )

        val mapped = PlayBridgeResponseMapper.toGetterBridgeResponse(clientJson)
        assertEquals("ok", mapped.getString("status"))
        assertEquals("Demo", mapped.getString("title"))
        assertEquals("2.1.0", mapped.getString("version_name"))
        assertEquals(210L, mapped.getLong("version_code"))
        val files = mapped.getJSONArray("files")
        assertEquals(4, files.length())
        assertEquals("base", files.getJSONObject(0).getString("kind"))
        assertEquals("deadbeef", files.getJSONObject(0).getString("sha256"))
        assertEquals(99L, files.getJSONObject(0).getLong("size"))
        assertEquals("split", files.getJSONObject(1).getString("kind"))
        assertEquals("obb", files.getJSONObject(2).getString("kind"))
        assertEquals("patch", files.getJSONObject(3).getString("kind"))
        assertFalse(files.getJSONObject(1).has("sha256"))
    }

    @Test
    fun mapsErrorStatusesToGetterContract() {
        assertEquals("requires_account", PlayBridgeResponseMapper.mapStatus("requires_account"))
        assertEquals("requires_account", PlayBridgeResponseMapper.mapStatus("app_not_purchased"))
        assertEquals("requires_account", PlayBridgeResponseMapper.mapStatus("unauthorized"))
        assertEquals("rate_limited", PlayBridgeResponseMapper.mapStatus("rate_limited"))
        assertEquals("not_found", PlayBridgeResponseMapper.mapStatus("not_found"))
        assertEquals("unavailable", PlayBridgeResponseMapper.mapStatus("network_error"))
        assertEquals("unavailable", PlayBridgeResponseMapper.mapStatus("unknown"))

        val err = PlayBridgeResponseMapper.toGetterBridgeResponse(
            JSONObject()
                .put("ok", false)
                .put("error_code", "rate_limited")
                .put("message", "429"),
        )
        assertEquals("rate_limited", err.getString("status"))
        assertEquals("429", err.getString("message"))
    }
}
