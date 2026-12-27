package net.xzos.upgradeall

import com.aurora.gplayapi.PlayException
import com.aurora.gplayapi.model.AppFile
import java.io.IOException
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class PlayBridgeAndSecretRefTest {
    @Test
    fun acceptsValidSecretRefs() {
        assertEquals("google_play.email", SecretRefValidator.requireValid("google_play.email"))
        assertEquals("google_play.aas_token", SecretRefValidator.requireValid("google_play.aas_token"))
        assertEquals("coolapk.cookie", SecretRefValidator.requireValid("coolapk.cookie"))
        assertEquals("a.b.c_1", SecretRefValidator.requireValid("a.b.c_1"))
    }

    @Test(expected = IllegalArgumentException::class)
    fun rejectsSingleSegmentSecretRef() {
        SecretRefValidator.requireValid("google_play")
    }

    @Test(expected = IllegalArgumentException::class)
    fun rejectsUppercaseSecretRef() {
        SecretRefValidator.requireValid("google_play.Token")
    }

    @Test
    fun accepts128ByteSecretRef() {
        val ref = "gp.".padEnd(128, 'a')
        assertEquals(ref, SecretRefValidator.requireValid(ref))
    }

    @Test(expected = IllegalArgumentException::class)
    fun rejects129ByteSecretRef() {
        SecretRefValidator.requireValid("gp.".padEnd(129, 'a'))
    }

    @Test
    fun masksEmailAndGsfId() {
        assertEquals("a***@example.com", PlayFormatters.maskEmail("alice@example.com"))
        assertEquals("***", PlayFormatters.maskEmail("not-an-email"))
        assertEquals("****7890", PlayFormatters.maskGsfId("1234567890"))
        assertEquals("****", PlayFormatters.maskGsfId("123"))
    }

    @Test
    fun mapsPlayExceptionsToTypedErrorCodes() {
        assertEquals("requires_account", PlayFormatters.mapErrorCode(PlayException.RequiresAccount("library")))
        assertEquals("app_not_purchased", PlayFormatters.mapErrorCode(PlayException.AppNotPurchased(403)))
        assertEquals("unauthorized", PlayFormatters.mapErrorCode(PlayException.Unauthorized(401)))
        assertEquals("rate_limited", PlayFormatters.mapErrorCode(PlayException.RateLimited(429)))
        assertEquals("not_found", PlayFormatters.mapErrorCode(PlayException.NotFound(404)))
        assertEquals("not_found", PlayFormatters.mapErrorCode(PlayException.AppRemoved(7)))
        assertEquals("network_error", PlayFormatters.mapErrorCode(IOException("timeout")))
        assertEquals("network_error", PlayFormatters.mapErrorCode(PlayException.ServerError(503)))
        assertEquals("unknown", PlayFormatters.mapErrorCode(PlayException.AppNotSupported(2)))
    }

    @Test
    fun serializesArtifactMetadataWithoutEmptyHashes() {
        val file = AppFile(
            name = "base.apk",
            url = "https://example.invalid/base.apk",
            size = 42L,
            type = AppFile.Type.BASE,
            sha256 = "abc123",
            sha1 = "",
            md5 = "",
        )
        val json = PlayFormatters.artifactToJson(file, requiresAuthCookies = true)
        assertEquals("base.apk", json.getString("name"))
        assertEquals("https://example.invalid/base.apk", json.getString("url"))
        assertEquals(42L, json.getLong("size"))
        assertEquals("base", json.getString("file_type"))
        assertEquals("abc123", json.getString("sha256"))
        assertFalse(json.has("sha1"))
        assertFalse(json.has("md5"))
        assertTrue(json.getBoolean("requires_auth_cookies"))
        assertFalse(json.getBoolean("requires_auth_headers"))
    }
}
