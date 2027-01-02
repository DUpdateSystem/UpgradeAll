package net.xzos.upgradeall.getter.platform

import android.content.Context
import android.os.Build
import android.os.UserManager
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import java.io.File
import java.security.KeyStore
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

/** Private JNI adapter. Neither provider credentials nor Flutter can select this alias. */
object PeerKeyStore {
    private const val STORE = "AndroidKeyStore"
    private const val ALIAS = "net.xzos.upgradeall.peer_identity.v1"
    private const val IV_BYTES = 12

    @JvmStatic
    @Synchronized
    fun transform(context: Context, directory: String, create: Boolean, input: ByteArray): ByteArray {
        val store by lazy { KeyStore.getInstance(STORE).apply { load(null) } }
        return protect(
            unlocked = {
                // Credential storage stays unlocked when the screen locks again.
                Build.VERSION.SDK_INT >= Build.VERSION_CODES.N &&
                    context.getSystemService(UserManager::class.java)?.isUserUnlocked == true &&
                    directory == File(context.filesDir, "getter").absolutePath
            },
            create = create,
            input = input,
            existing = {
                val key = store.getKey(ALIAS, null)
                if (key == null) {
                    check(!store.containsAlias(ALIAS))
                    null
                } else {
                    key as SecretKey
                }
            },
            generate = {
                val spec = KeyGenParameterSpec.Builder(
                    ALIAS, KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT,
                ).setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                    .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                    .setKeySize(256)
                    .setUserAuthenticationRequired(false)
                    .build()
                KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, STORE).run {
                    init(spec)
                    generateKey()
                }
            },
        )
    }

    internal fun protect(
        unlocked: () -> Boolean,
        create: Boolean,
        input: ByteArray,
        existing: () -> SecretKey?,
        generate: () -> SecretKey,
    ): ByteArray {
        try {
            check(unlocked())
            val key = existing()
            val cipher = Cipher.getInstance("AES/GCM/NoPadding")
            if (create) {
                check(key == null)
                cipher.init(Cipher.ENCRYPT_MODE, generate())
                val iv = cipher.iv
                check(iv.size == IV_BYTES)
                return iv + cipher.doFinal(input)
            }
            check(key != null && input.size > IV_BYTES + 16)
            cipher.init(Cipher.DECRYPT_MODE, key, GCMParameterSpec(128, input, 0, IV_BYTES))
            return cipher.doFinal(input, IV_BYTES, input.size - IV_BYTES)
        } finally {
            if (create) input.fill(0)
        }
    }
}
