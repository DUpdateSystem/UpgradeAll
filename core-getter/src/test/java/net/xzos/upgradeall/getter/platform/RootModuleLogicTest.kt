package net.xzos.upgradeall.getter.platform

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class RootModuleLogicTest {
    @Test
    fun parseModulePropHandlesCommentsAndMissingVersionCode() {
        val prop = """
            # module metadata
            id=zygisk_lsposed
            name=LSPosed
            version=v1.9.2 (7024)
            versionCode=7024
            author=LSPosed
        """.trimIndent()
        val parsed = RootModuleLogic.parseModuleProp(prop, fallbackModuleId = "fallback")!!
        assertEquals("zygisk_lsposed", parsed.moduleId)
        assertEquals("LSPosed", parsed.name)
        assertEquals("v1.9.2 (7024)", parsed.versionName)
        assertEquals(7024L, parsed.versionCode)
        assertTrue(parsed.enabled)
        assertFalse(parsed.pendingReboot)

        val minimal = RootModuleLogic.parseModuleProp("version=1.0\nversionCode=abc", "my_mod")!!
        assertEquals("my_mod", minimal.moduleId)
        assertNull(minimal.versionCode)
    }

    @Test
    fun pendingUpdateTakesPrecedenceOverActiveModule() {
        val merged = RootModuleLogic.mergeModuleProps(
            activeProps = mapOf(
                "zygisk_sui" to "id=zygisk_sui\nname=Sui\nversion=v13.5.0\nversionCode=13500",
                "riru-core" to "id=riru-core\nname=Riru\nversion=v26.1.7\nversionCode=26017",
            ),
            pendingUpdateProps = mapOf(
                "zygisk_sui" to "id=zygisk_sui\nname=Sui\nversion=v13.6.0\nversionCode=13600",
                "uperf" to "id=uperf\nname=Uperf\nversion=v3\nversionCode=300",
            ),
            disabledIds = setOf("riru-core"),
            removeIds = setOf("uperf"),
        )
        assertEquals(3, merged.size)
        val riru = merged.first { it.moduleId == "riru-core" }
        assertFalse(riru.enabled)
        assertFalse(riru.pendingReboot)

        val uperf = merged.first { it.moduleId == "uperf" }
        assertTrue(uperf.pendingReboot)
        assertTrue(uperf.removeMarked)

        val sui = merged.first { it.moduleId == "zygisk_sui" }
        assertEquals("v13.6.0", sui.versionName)
        assertEquals(13600L, sui.versionCode)
        assertTrue(sui.pendingReboot)
    }

    @Test
    fun parseDetectAndListOutputs() {
        val detectOutput = """
            MANAGER:magisk|/data/adb/magisk/magisk|27.0:MAGISK
            MANAGER:kernelsu|/data/adb/ksud|ksud 3.3.2
            MANAGER:apatch|/data/adb/apd|11307
            noise line
        """.trimIndent()
        val managers = RootModuleLogic.parseDetectOutput(detectOutput)
        assertEquals(3, managers.size)
        assertEquals(RootManagerKind.MAGISK, managers[0].kind)
        assertEquals("/data/adb/magisk/magisk", managers[0].binaryPath)
        assertEquals("27.0:MAGISK", managers[0].version)
        assertEquals(RootManagerKind.KERNELSU, managers[1].kind)
        assertEquals(RootManagerKind.APATCH, managers[2].kind)

        val listOutput = """
            ===FLAG:disabled:old_mod===
            ===SRC:active:old_mod===
            id=old_mod
            name=Old
            version=1.0
            versionCode=1
            ===END===
            ===SRC:active:sui===
            id=sui
            name=Sui
            version=13.5
            versionCode=135
            ===END===
            ===SRC:update:sui===
            id=sui
            name=Sui
            version=13.6
            versionCode=136
            ===END===
        """.trimIndent()
        val modules = RootModuleLogic.parseListModulesOutput(listOutput)
        assertEquals(2, modules.size)
        val sui = modules.first { it.moduleId == "sui" }
        assertEquals("13.6", sui.versionName)
        assertTrue(sui.pendingReboot)
    }

    @Test
    fun validatesZipPathsAndBuildsSafeInstallCommands() {
        val safe = RootModuleLogic.validateModuleZipPath(
            "/data/user/0/pkg/cache/mod's.zip",
            "/data/user/0/pkg/cache/mod's.zip",
        )
        assertEquals(
            "'/data/adb/magisk/magisk' --install-module '/data/user/0/pkg/cache/mod'\\''s.zip'",
            RootModuleLogic.buildInstallCommand(RootManagerKind.MAGISK, "/data/adb/magisk/magisk", safe),
        )
        assertEquals(
            "'/data/adb/ksud' module install '/tmp/mod.zip'",
            RootModuleLogic.buildInstallCommand(RootManagerKind.KERNELSU, "/data/adb/ksud", "/tmp/mod.zip"),
        )
        assertEquals(
            "'/data/adb/apd' module install '/tmp/mod.zip'",
            RootModuleLogic.buildInstallCommand(RootManagerKind.APATCH, "/data/adb/apd", "/tmp/mod.zip"),
        )
    }

    @Test(expected = IllegalArgumentException::class)
    fun rejectsNonZipPath() {
        RootModuleLogic.validateModuleZipPath("/tmp/mod.apk", "/tmp/mod.apk")
    }

    @Test(expected = IllegalArgumentException::class)
    fun rejectsPathTraversal() {
        RootModuleLogic.validateModuleZipPath("/tmp/../evil.zip", "/evil.zip")
    }

    @Test
    fun secretAndPlayBridgeCallbacksHandleRegistrationAndErrors() {
        SecretStoreBridge.register(null)
        assertFalse(SecretStoreBridge.isRegistered())
        assertEquals(SecretStoreBridge.RESULT_UNAVAILABLE, SecretStoreBridge.has("github.pat"))
        assertNull(SecretStoreBridge.getForHost("github.pat"))

        val store = linkedMapOf<String, String>()
        val callback = object : HostSecretStoreCallback {
            override fun has(ref: String): Boolean = store.containsKey(ref)
            override fun put(ref: String, value: String) {
                require(ref.contains("."))
                store[ref] = value
            }
            override fun delete(ref: String): Boolean = store.remove(ref) != null
            override fun getForHost(ref: String): String? = store[ref]
        }
        SecretStoreBridge.register(callback)
        assertTrue(SecretStoreBridge.isRegistered())
        assertEquals(SecretStoreBridge.RESULT_OK, SecretStoreBridge.put("github.pat", "ghp_test"))
        assertEquals(SecretStoreBridge.RESULT_TRUE, SecretStoreBridge.has("github.pat"))
        assertEquals("ghp_test", SecretStoreBridge.getForHost("github.pat"))
        assertEquals(SecretStoreBridge.RESULT_INVALID_REF, SecretStoreBridge.put("bad", "x"))
        assertEquals(SecretStoreBridge.RESULT_TRUE, SecretStoreBridge.delete("github.pat"))
        SecretStoreBridge.unregisterIfSame(callback)
        assertFalse(SecretStoreBridge.isRegistered())

        GooglePlayBridge.register(null)
        assertFalse(GooglePlayBridge.isAvailable())
        assertTrue(GooglePlayBridge.fetchRelease("{}").contains("unavailable"))
        assertEquals("a\\\"b\\nc", GooglePlayBridge.escapeJsonString("a\"b\nc"))
    }
}
