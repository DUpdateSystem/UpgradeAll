package net.xzos.upgradeall.getter.platform

import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertThrows
import org.junit.Test

class PeerKeyStoreTest {
    @Test
    fun failedLookupIsNotAnEmptyAlias() {
        val input = ByteArray(50) { 1 }
        assertThrows(java.security.KeyStoreException::class.java) {
            PeerKeyStore.protect({ true }, true, input,
                existing = { throw java.security.KeyStoreException() },
                generate = { error("must not replace the key") },
            )
        }
        assertArrayEquals(ByteArray(input.size), input)
    }

    @Test
    fun firstUnlockGatesAccessAndOnlyNewIdentitiesCreateKeys() {
        var alias: SecretKey? = null
        var creations = 0
        fun protect(unlocked: Boolean, create: Boolean, data: ByteArray) = PeerKeyStore.protect(
            { unlocked }, create, data,
            existing = { alias },
            generate = {
                creations++
                KeyGenerator.getInstance("AES").apply { init(256) }.generateKey().also { alias = it }
            },
        )
        val secret = ByteArray(64) { it.toByte() }
        assertThrows(Exception::class.java) { protect(false, true, secret.copyOf()) }
        assertEquals(0, creations)
        val input = secret.copyOf()
        val sealed = protect(true, true, input)
        assertArrayEquals(ByteArray(input.size), input)
        assertFalse(secret.contentEquals(sealed))
        assertThrows(Exception::class.java) { protect(false, false, sealed) }
        // The user remains unlocked in Android's credential storage sense after locking the screen.
        assertArrayEquals(secret, protect(true, false, sealed))
        assertThrows(Exception::class.java) { protect(true, true, secret.copyOf()) }
        val damaged = sealed.copyOf().also { it[it.lastIndex] = (it.last() + 1).toByte() }
        assertThrows(Exception::class.java) { protect(true, false, damaged) }
        assertThrows(Exception::class.java) { protect(true, false, ByteArray(12)) }
        assertArrayEquals(secret, protect(true, false, sealed))
        alias = null
        assertThrows(Exception::class.java) { protect(true, false, sealed) }
        assertEquals(1, creations)
    }
}
