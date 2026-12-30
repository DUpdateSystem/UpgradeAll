package net.xzos.upgradeall

import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class NativeLibraryLoadFailureTest {
    @Test
    fun wrongArchitectureDlopenFailureIsAbiMismatch() {
        val error = UnsatisfiedLinkError(
            "dlopen failed: \"libapi_proxy.so\" is for EM_AARCH64 (183) instead of EM_X86_64 (62)",
        )
        assertTrue(NativeLibraryLoadFailure.isLoadFailure(error))
        assertEquals("bridge.abi_mismatch", NativeLibraryLoadFailure.errorCode(error))
    }

    @Test
    fun wrappedInitializerFailureIsAbiMismatch() {
        val cause = UnsatisfiedLinkError("dlopen failed: library \"libapi_proxy.so\" not found")
        val error = ExceptionInInitializerError(cause)
        assertEquals("bridge.abi_mismatch", NativeLibraryLoadFailure.errorCode(error))
        assertEquals(cause.message, NativeLibraryLoadFailure.rootMessage(error))
    }

    @Test
    fun laterNoClassDefFoundForNativeLibIsAbiMismatch() {
        val error = NoClassDefFoundError(
            "Could not initialize class net.xzos.upgradeall.getter.NativeLib",
        )
        assertEquals("bridge.abi_mismatch", NativeLibraryLoadFailure.errorCode(error))
    }

    @Test
    fun unrelatedLinkageErrorKeepsGenericCode() {
        val error = VerifyError("bad class file")
        assertFalse(NativeLibraryLoadFailure.isLoadFailure(error))
        assertEquals("bridge.native_unavailable", NativeLibraryLoadFailure.errorCode(error))
    }

    @Test
    fun detailsPrintPrimaryAndSupportedAbis() {
        val json = JSONObject(
            NativeLibraryLoadFailure.deviceAbiDetails(
                arrayOf("x86_64", "arm64-v8a"),
                "dlopen failed",
            ),
        )
        assertEquals("android", json.getString("platform"))
        assertEquals("x86_64", json.getString("primary_abi"))
        assertEquals("arm64-v8a", json.getJSONArray("supported_abis").getString(1))
    }
}
