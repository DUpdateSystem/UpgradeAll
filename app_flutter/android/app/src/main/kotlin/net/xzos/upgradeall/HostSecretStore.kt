package net.xzos.upgradeall

import android.content.Context
import android.content.SharedPreferences
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.Base64
import java.security.GeneralSecurityException
import java.security.KeyStore
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

/**
 * Validates provider secret reference slot names against getter's
 * provider-setup contract: lowercase dot-separated segments, max 128 bytes.
 */
object SecretRefValidator {
    const val MAX_REF_LENGTH_BYTES: Int = 128

    private val REF_REGEX = Regex("^[a-z][a-z0-9_]*(\\.[a-z0-9_]+)+$")

    fun requireValid(ref: String): String {
        val bytes = ref.toByteArray(Charsets.UTF_8)
        require(bytes.isNotEmpty() && bytes.size <= MAX_REF_LENGTH_BYTES) {
            "Invalid secret_ref '$ref': length must be 1..$MAX_REF_LENGTH_BYTES bytes"
        }
        require(REF_REGEX.matches(ref)) {
            "Invalid secret_ref '$ref': must match ^[a-z][a-z0-9_]*(\\.[a-z0-9_]+)+$"
        }
        return ref
    }
}

/**
 * Android Keystore-backed encrypted key/value store for provider credentials.
 *
 * Raw secret values are encrypted with a hardware/Keystore-backed AES-256-GCM
 * key and persisted in an app-private SharedPreferences file excluded from
 * cloud backup and device transfer. Raw values are strictly internal to the
 * Android host/bridge layer and must never be returned to Flutter or Lua.
 */
class HostSecretStore(context: Context) {
    private val prefs: SharedPreferences = context.applicationContext.getSharedPreferences(
        PREFS_NAME,
        Context.MODE_PRIVATE,
    )
    private val lock = Any()

    /**
     * Returns true if a non-empty encrypted entry exists for [ref].
     */
    fun has(ref: String): Boolean {
        val validRef = SecretRefValidator.requireValid(ref)
        return synchronized(lock) {
            !prefs.getString(validRef, null).isNullOrEmpty()
        }
    }

    /**
     * Encrypts and persists [value] under [ref]. Rejects empty values.
     */
    fun put(ref: String, value: String) {
        val validRef = SecretRefValidator.requireValid(ref)
        require(value.isNotEmpty()) {
            "Secret value for '$validRef' must not be empty"
        }
        synchronized(lock) {
            val cipher = Cipher.getInstance(CIPHER_TRANSFORMATION)
            cipher.init(Cipher.ENCRYPT_MODE, getOrCreateKey())
            val iv = cipher.iv
            val ciphertext = cipher.doFinal(value.toByteArray(Charsets.UTF_8))
            val encoded = encodePayload(iv, ciphertext)
            val saved = prefs.edit().putString(validRef, encoded).commit()
            check(saved) { "Failed to persist encrypted secret for '$validRef'" }
        }
    }

    /**
     * Decrypts and returns the secret stored under [ref] for host/bridge use only.
     *
     * Never expose this method over a MethodChannel to Flutter or into Lua.
     */
    internal fun get(ref: String): String? {
        val validRef = SecretRefValidator.requireValid(ref)
        return synchronized(lock) {
            val encoded = prefs.getString(validRef, null) ?: return@synchronized null
            val payload = decodePayload(encoded)
            if (payload == null) {
                prefs.edit().remove(validRef).commit()
                return@synchronized null
            }
            try {
                val cipher = Cipher.getInstance(CIPHER_TRANSFORMATION)
                val spec = GCMParameterSpec(GCM_TAG_LENGTH_BITS, payload.first)
                cipher.init(Cipher.DECRYPT_MODE, getOrCreateKey(), spec)
                val plaintext = cipher.doFinal(payload.second)
                String(plaintext, Charsets.UTF_8)
            } catch (_: GeneralSecurityException) {
                // Keystore key invalidated or blob corrupted; drop unreadable entry.
                prefs.edit().remove(validRef).commit()
                null
            } catch (_: IllegalArgumentException) {
                prefs.edit().remove(validRef).commit()
                null
            }
        }
    }

    /**
     * Removes the secret stored under [ref]. Returns true if an entry existed.
     */
    fun delete(ref: String): Boolean {
        val validRef = SecretRefValidator.requireValid(ref)
        return synchronized(lock) {
            val existed = prefs.contains(validRef)
            if (existed) {
                prefs.edit().remove(validRef).commit()
            }
            existed
        }
    }

    /**
     * Returns sorted secret_ref names currently stored, never their values.
     */
    fun listRefs(): List<String> = synchronized(lock) {
        prefs.all.keys.sorted()
    }

    private fun getOrCreateKey(): SecretKey {
        val keyStore = KeyStore.getInstance(ANDROID_KEYSTORE).apply { load(null) }
        val existing = keyStore.getKey(KEY_ALIAS, null) as? SecretKey
        if (existing != null) {
            return existing
        }
        val keyGenerator = KeyGenerator.getInstance(
            KeyProperties.KEY_ALGORITHM_AES,
            ANDROID_KEYSTORE,
        )
        val spec = KeyGenParameterSpec.Builder(
            KEY_ALIAS,
            KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT,
        )
            .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
            .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
            .setKeySize(AES_KEY_SIZE_BITS)
            .setRandomizedEncryptionRequired(true)
            .build()
        keyGenerator.init(spec)
        return keyGenerator.generateKey()
    }

    private fun encodePayload(iv: ByteArray, ciphertext: ByteArray): String {
        val ivB64 = Base64.encodeToString(iv, Base64.NO_WRAP)
        val ctB64 = Base64.encodeToString(ciphertext, Base64.NO_WRAP)
        return "$PAYLOAD_VERSION:$ivB64:$ctB64"
    }

    private fun decodePayload(encoded: String): Pair<ByteArray, ByteArray>? {
        val parts = encoded.split(':', limit = 3)
        if (parts.size != 3 || parts[0] != PAYLOAD_VERSION) {
            return null
        }
        return try {
            val iv = Base64.decode(parts[1], Base64.NO_WRAP)
            val ciphertext = Base64.decode(parts[2], Base64.NO_WRAP)
            if (iv.isEmpty() || ciphertext.isEmpty()) null else Pair(iv, ciphertext)
        } catch (_: IllegalArgumentException) {
            null
        }
    }

    companion object {
        const val PREFS_NAME: String = "upgradeall_host_secrets"
        private const val ANDROID_KEYSTORE = "AndroidKeyStore"
        private const val KEY_ALIAS = "net.xzos.upgradeall.host_secrets.v1"
        private const val CIPHER_TRANSFORMATION = "AES/GCM/NoPadding"
        private const val AES_KEY_SIZE_BITS = 256
        private const val GCM_TAG_LENGTH_BITS = 128
        private const val PAYLOAD_VERSION = "v1"
    }
}
