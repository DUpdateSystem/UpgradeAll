package net.xzos.upgradeall

import java.io.File
import java.nio.file.Files
import java.util.zip.ZipEntry
import java.util.zip.ZipOutputStream
import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Assert.fail
import org.junit.Test

class InstallLogicTest {
    private fun tempDir(): File = Files.createTempDirectory("install-logic").toFile()

    private fun apk(dir: File, name: String, bytes: ByteArray = byteArrayOf(0x50, 0x4B, 0x03, 0x04, 1, 2, 3)): File {
        val file = File(dir, name)
        file.parentFile?.mkdirs()
        file.writeBytes(bytes)
        return file
    }

    @Test
    fun mapsPackageInstallerStatuses() {
        assertEquals(
            InstallLogic.SessionOutcome.PENDING_USER_ACTION,
            InstallLogic.mapSessionStatus(InstallLogic.STATUS_PENDING_USER_ACTION).outcome,
        )
        assertFalse(InstallLogic.mapSessionStatus(-1).outcome.terminal)
        assertEquals(InstallLogic.SessionOutcome.SUCCESS, InstallLogic.mapSessionStatus(0).outcome)
        assertEquals(InstallLogic.SessionOutcome.ABORTED, InstallLogic.mapSessionStatus(3).outcome)
        for (status in listOf(1, 2, 4, 5, 6, 7, 8, 42)) {
            val mapped = InstallLogic.mapSessionStatus(status)
            assertEquals("status $status", InstallLogic.SessionOutcome.FAILURE, mapped.outcome)
            assertTrue(mapped.outcome.terminal)
        }
        assertEquals("STATUS_FAILURE_STORAGE", InstallLogic.statusName(6))
        assertEquals("STATUS_UNKNOWN(42)", InstallLogic.statusName(42))
    }

    @Test
    fun buildsSessionResultPayloads() {
        val success = InstallLogic.sessionResultJson(
            InstallLogic.mapSessionStatus(0),
            "task-1",
            7,
            "org.example",
            null,
        )
        assertEquals("upgradeall-install-result", success.getString("format"))
        assertEquals("success", success.getString("status"))
        assertTrue(success.getBoolean("ok"))
        assertEquals("task-1", success.getString("task_id"))
        assertEquals(7, success.getInt("session_id"))
        assertTrue(success.isNull("error_code"))

        val aborted = InstallLogic.sessionResultJson(
            InstallLogic.mapSessionStatus(3),
            "task-1",
            8,
            null,
            "cancelled by user",
        )
        assertEquals("aborted", aborted.getString("status"))
        assertFalse(aborted.getBoolean("ok"))
        assertEquals("status_failure_aborted", aborted.getString("error_code"))
        assertEquals("cancelled by user", aborted.getString("message"))
        assertTrue(aborted.isNull("package_name"))

        val blocked = InstallLogic.sessionResultJson(InstallLogic.mapSessionStatus(2), null, null, null, null)
        assertEquals("failure", blocked.getString("status"))
        assertEquals("status_failure_blocked", blocked.getString("error_code"))
    }

    @Test
    fun resolvesSingleApk() {
        val dir = tempDir()
        val file = apk(dir, "app.apk")
        val input = InstallLogic.resolveApkInputs(listOf(file.path))
        assertEquals(1, input.files.size)
        assertFalse(input.split)
        assertEquals(file.length(), input.totalBytes)
    }

    @Test
    fun resolvesSplitApksBaseFirst() {
        val dir = tempDir()
        val split = apk(dir, "split_config.arm64_v8a.apk")
        val base = apk(dir, "base.apk")
        val input = InstallLogic.resolveApkInputs(listOf(split.path, base.path))
        assertTrue(input.split)
        assertEquals(listOf("base.apk", "split_config.arm64_v8a.apk"), input.files.map { it.name })
    }

    @Test
    fun resolvesDirectoryOfSplits() {
        val dir = tempDir()
        val set = File(dir, "set").apply { mkdirs() }
        apk(set, "base.apk")
        apk(set, "split_config.xxhdpi.apk")
        File(set, "manifest.json").writeText("{}")
        val input = InstallLogic.resolveApkInputs(listOf(set.path))
        assertTrue(input.split)
        assertEquals(2, input.files.size)
    }

    @Test
    fun extractsApksBundle() {
        val dir = tempDir()
        val bundle = File(dir, "app.apks")
        ZipOutputStream(bundle.outputStream()).use { zip ->
            for (name in listOf("splits/split_config.en.apk", "splits/base.apk", "toc.pb")) {
                zip.putNextEntry(ZipEntry(name))
                zip.write(byteArrayOf(0x50, 0x4B, 0x03, 0x04, 9))
                zip.closeEntry()
            }
        }
        val input = InstallLogic.resolveApkInputs(listOf(bundle.path), File(dir, "extract"))
        assertTrue(input.split)
        assertEquals(listOf("base.apk", "split_config.en.apk"), input.files.map { it.name })
    }

    @Test
    fun rejectsInvalidApkInputs() {
        val dir = tempDir()
        val missing = File(dir, "missing.apk")
        val text = apk(dir, "fake.apk", "not a zip".toByteArray())
        val empty = apk(dir, "empty.apk", ByteArray(0))
        val zip = apk(dir, "module.zip")
        val cases = listOf(
            emptyList(),
            listOf(missing.path),
            listOf(text.path),
            listOf(empty.path),
            listOf(zip.path),
        )
        for (case in cases) {
            try {
                InstallLogic.resolveApkInputs(case)
                fail("expected rejection for $case")
            } catch (_: IllegalArgumentException) {
            }
        }
    }

    @Test
    fun sessionEntryNamesAreUniqueAndSafe() {
        assertEquals("0-base.apk", InstallLogic.sessionEntryName(0, File("/x/base.apk")))
        assertEquals("1-a_b.apk", InstallLogic.sessionEntryName(1, File("/x/a b.apk")))
    }

    @Test
    fun mapsMagiskInstallResults() {
        val ok = InstallLogic.magiskResultJson(
            JSONObject().put("status", "ok").put("manager", "kernelsu").put("exit_code", 0)
                .put("stdout", "done").put("stderr", "").put("error", JSONObject.NULL).toString(),
            "task-m",
        )
        assertEquals("success", ok.getString("status"))
        assertEquals("magisk_module", ok.getString("installer"))
        assertEquals("kernelsu", ok.getString("manager"))
        assertEquals("task-m", ok.getString("task_id"))
        assertTrue(ok.getBoolean("reboot_required"))

        val noRoot = InstallLogic.magiskResultJson(
            JSONObject().put("status", "root_unavailable").put("manager", JSONObject.NULL)
                .put("exit_code", -1).put("error", "su command unavailable").toString(),
            null,
        )
        assertEquals("failure", noRoot.getString("status"))
        assertEquals("root_unavailable", noRoot.getString("error_code"))
        assertEquals("su command unavailable", noRoot.getString("message"))
        assertTrue(noRoot.isNull("manager"))

        val invalid = InstallLogic.magiskResultJson("not json", null)
        assertEquals("failure", invalid.getString("status"))
    }

    @Test
    fun routesInstallerKinds() {
        assertEquals("magisk_module", InstallLogic.inferInstallerKind("magisk_module", "/d/x.apk"))
        assertEquals("package_installer", InstallLogic.inferInstallerKind("android_apk", "/d/x.zip"))
        assertEquals("magisk_module", InstallLogic.inferInstallerKind(null, "/d/module.zip"))
        assertEquals("package_installer", InstallLogic.inferInstallerKind(null, "/d/app.apk"))
        assertEquals("package_installer", InstallLogic.inferInstallerKind(null, "/d/app.apks"))
    }

    @Test
    fun mapsResultsForGetterAndExportNames() {
        assertEquals("succeeded", InstallLogic.getterResultFor("success"))
        assertEquals("canceled", InstallLogic.getterResultFor("aborted"))
        assertEquals("canceled", InstallLogic.getterResultFor("cancelled"))
        assertEquals("failed", InstallLogic.getterResultFor("failure"))
        assertNull(InstallLogic.getterResultFor("pending_user_action"))
        assertNull(InstallLogic.getterResultFor("handed_off"))

        assertEquals(InstallLogic.MIME_APK, InstallLogic.mimeTypeFor("a.APK"))
        assertEquals(InstallLogic.MIME_ZIP, InstallLogic.mimeTypeFor("m.zip"))
        assertEquals(InstallLogic.MIME_OCTET, InstallLogic.mimeTypeFor("blob"))
        assertEquals("a.apk", InstallLogic.suggestedExportName("/d/a.apk", null))
        assertEquals("custom.apk", InstallLogic.suggestedExportName("/d/a.apk", "custom.apk"))
        assertEquals("a.apk", InstallLogic.suggestedExportName("/d/a.apk", "../a.apk"))
    }
}
