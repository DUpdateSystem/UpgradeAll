package net.xzos.upgradeall

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class PlayWebLoginParserTest {
    @Test
    fun extractsOAuthTokenCookieWithoutExposingNeighbors() {
        assertEquals(
            "oauth2_4/test_token",
            PlayWebLoginParser.extractOAuthToken("SID=abc; oauth_token=oauth2_4/test_token; HSID=xyz"),
        )
        assertEquals(
            "quoted-token",
            PlayWebLoginParser.extractOAuthToken("oauth_token=\"quoted-token\""),
        )
        assertNull(PlayWebLoginParser.extractOAuthToken("SID=abc; HSID=xyz"))
        assertNull(PlayWebLoginParser.extractOAuthToken("oauth_token="))
        assertNull(PlayWebLoginParser.extractOAuthToken(null))
    }

    @Test
    fun extractsEmailAddressFromJsPayload() {
        assertEquals(
            "user.name@gmail.com",
            PlayWebLoginParser.extractEmailFromText("Signed in as user.name@gmail.com"),
        )
        assertNull(PlayWebLoginParser.extractEmailFromText("no email here"))
        assertNull(PlayWebLoginParser.extractEmailFromText(""))
    }

    @Test
    fun parsesAasTokenFromGoogleAuthResponse() {
        assertEquals(
            "aas_et/test_value",
            PlayFormatters.parseAuthTokenResponse("SID=abc\nToken=aas_et/test_value\nAuth=xyz"),
        )
        assertNull(PlayFormatters.parseAuthTokenResponse("Error=BadAuthentication"))
        assertNull(PlayFormatters.parseAuthTokenResponse("Token=   "))
    }

    @Test
    fun allowsOnlyHttpsGoogleOrigins() {
        assertTrue(PlayWebLoginParser.isAllowedNavigation("https", "accounts.google.com"))
        assertTrue(PlayWebLoginParser.isAllowedNavigation("https", "ssl.gstatic.com"))
        assertTrue(PlayWebLoginParser.isAllowedNavigation("https", "lh3.googleusercontent.com"))
        assertFalse(PlayWebLoginParser.isAllowedNavigation("http", "accounts.google.com"))
        assertFalse(PlayWebLoginParser.isAllowedNavigation("https", "evil-google.com"))
        assertFalse(PlayWebLoginParser.isAllowedNavigation("intent", "accounts.google.com"))
    }
}
