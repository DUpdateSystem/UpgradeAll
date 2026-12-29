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

/**
 * M2 gaps #12/#13 and staged artifact cleanup. Kept in InstallLogicTest so the
 * `UpgradeAll Rewrite Validation` Gradle filter (`--tests InstallLogicTest`)
 * executes them.
 */
class PrivilegedInstallLogicTest {
    private fun tempDir(): File = Files.createTempDirectory("privileged-install").toFile()

    private fun apk(dir: File, name: String): File {
        val file = File(dir, name)
        file.parentFile?.mkdirs()
        file.writeBytes(byteArrayOf(0x50, 0x4B, 0x03, 0x04, 1, 2, 3))
        return file
    }

    private class FakeShell(
        private val responder: (String) -> PrivilegedInstallLogic.CommandOutput?,
    ) : PrivilegedInstallLogic.PrivilegedShell {
        val scripts = mutableListOf<String>()
        val stdins = mutableListOf<String?>()

        override fun run(
            script: String,
            stdinFile: File?,
            timeoutMs: Long,
        ): PrivilegedInstallLogic.CommandOutput? {
            scripts.add(script)
            stdins.add(stdinFile?.name)
            return responder(script)
        }
    }

    private fun ok(stdout: String) = PrivilegedInstallLogic.CommandOutput(0, stdout, "")

    @Test
    fun quotesPathsForPosixShell() {
        assertEquals("'/a/b.apk'", PrivilegedInstallLogic.posixSingleQuote("/a/b.apk"))
        assertEquals("'/a/it'\\''s.apk'", PrivilegedInstallLogic.posixSingleQuote("/a/it's.apk"))
        assertEquals("'/a/\$(id);x.apk'", PrivilegedInstallLogic.posixSingleQuote("/a/\$(id);x.apk"))
    }

    @Test
    fun validatesShellApkPaths() {
        val dir = tempDir()
        val good = apk(dir, "base.apk")
        assertEquals(good.canonicalFile, PrivilegedInstallLogic.validateShellApkPath(good.path))

        val weird = apk(dir, "we ird'\$(x).apk")
        assertEquals(weird.canonicalFile, PrivilegedInstallLogic.validateShellApkPath(weird.path))

        fun rejected(path: String) {
            try {
                PrivilegedInstallLogic.validateShellApkPath(path)
                fail("expected rejection: " + path)
            } catch (_: IllegalArgumentException) {
            }
        }
        rejected(apk(dir, "module.zip").path)
        rejected(File(dir, "missing.apk").path)
        rejected(dir.path)
        rejected("relative/base.apk")
        rejected(good.path + "\n; rm -rf /")
        val notZip = File(dir, "fake.apk").apply { writeText("not a zip") }
        rejected(notZip.path)
    }

    @Test
    fun buildsSessionCommands() {
        assertEquals("pm install-create -S 300", PrivilegedInstallLogic.createSessionCommand(300))
        assertEquals(
            "pm install-write -S 100 42 '0-base.apk' -",
            PrivilegedInstallLogic.writeSessionCommand(42, "0-base.apk", 100),
        )
        assertEquals("pm install-commit 42", PrivilegedInstallLogic.commitSessionCommand(42))
        assertEquals("pm install-abandon 42", PrivilegedInstallLogic.abandonSessionCommand(42))
        try {
            PrivilegedInstallLogic.writeSessionCommand(42, "bad name;id", 100)
            fail("unsafe split name accepted")
        } catch (_: IllegalArgumentException) {
        }
    }

    @Test
    fun parsesSessionIdsAndPmOutcomes() {
        assertEquals(12345, PrivilegedInstallLogic.parseSessionId("Success: created install session [12345]"))
        assertEquals(7, PrivilegedInstallLogic.parseSessionId("Warning: x\nSuccess: created install session [7]\n"))
        assertNull(PrivilegedInstallLogic.parseSessionId("Error: can't create session"))

        assertTrue(PrivilegedInstallLogic.parsePmOutcome(ok("Success\n")).success)
        assertTrue(PrivilegedInstallLogic.parsePmOutcome(ok("")).success)

        val downgrade = PrivilegedInstallLogic.parsePmOutcome(
            PrivilegedInstallLogic.CommandOutput(1, "Failure [INSTALL_FAILED_VERSION_DOWNGRADE]", ""),
        )
        assertFalse(downgrade.success)
        assertEquals("INSTALL_FAILED_VERSION_DOWNGRADE", downgrade.failureCode)

        val detailed = PrivilegedInstallLogic.parsePmOutcome(
            PrivilegedInstallLogic.CommandOutput(
                1,
                "",
                "Failure [INSTALL_FAILED_INVALID_APK: Failed to extract native libraries, res=-2]",
            ),
        )
        assertEquals("INSTALL_FAILED_INVALID_APK", detailed.failureCode)

        val silent = PrivilegedInstallLogic.parsePmOutcome(PrivilegedInstallLogic.CommandOutput(255, "", ""))
        assertFalse(silent.success)
        assertEquals("INSTALL_FAILED", silent.failureCode)
    }

    @Test
    fun installsSplitApksThroughSession() {
        val dir = tempDir()
        val base = apk(dir, "base.apk")
        val split = apk(dir, "split_config.arm64_v8a.apk")
        val shell = FakeShell { script ->
            when {
                script.startsWith("pm install-create") -> ok("Success: created install session [321]")
                else -> ok("Success")
            }
        }
        val result = PrivilegedInstallLogic.installWithSession(
            PrivilegedInstallLogic.KIND_ROOT_APK,
            shell,
            listOf(base, split),
            "task-1",
            "org.example",
            "root_unavailable",
            "no root",
        )
        assertEquals("success", result.getString("status"))
        assertEquals("root_apk", result.getString("installer"))
        assertEquals(321, result.getInt("session_id"))
        assertEquals("task-1", result.getString("task_id"))
        assertTrue(result.getBoolean("split"))
        assertEquals(
            listOf(
                "pm install-create -S " + (base.length() + split.length()),
                "pm install-write -S " + base.length() + " 321 '0-base.apk' -",
                "pm install-write -S " + split.length() + " 321 '1-split_config.arm64_v8a.apk' -",
                "pm install-commit 321",
            ),
            shell.scripts,
        )
        assertEquals(listOf(null, "base.apk", "split_config.arm64_v8a.apk", null), shell.stdins)
    }

    @Test
    fun abandonsSessionWhenCommitFails() {
        val dir = tempDir()
        val base = apk(dir, "app.apk")
        val shell = FakeShell { script ->
            when {
                script.startsWith("pm install-create") -> ok("Success: created install session [9]")
                script.startsWith("pm install-commit") ->
                    PrivilegedInstallLogic.CommandOutput(1, "Failure [INSTALL_FAILED_UPDATE_INCOMPATIBLE]", "")
                else -> ok("Success")
            }
        }
        val result = PrivilegedInstallLogic.installWithSession(
            PrivilegedInstallLogic.KIND_SHIZUKU_APK,
            shell,
            listOf(base),
            null,
            null,
            "shizuku_unavailable",
            "no shizuku",
        )
        assertEquals("failure", result.getString("status"))
        assertEquals("shizuku_apk", result.getString("installer"))
        assertEquals("INSTALL_FAILED_UPDATE_INCOMPATIBLE", result.getString("error_code"))
        assertEquals(9, result.getInt("session_id"))
        assertEquals("pm install-abandon 9", shell.scripts.last())
    }

    @Test
    fun abandonsSessionWhenWriteFails() {
        val dir = tempDir()
        val base = apk(dir, "app.apk")
        val shell = FakeShell { script ->
            when {
                script.startsWith("pm install-create") -> ok("Success: created install session [5]")
                script.startsWith("pm install-write") ->
                    PrivilegedInstallLogic.CommandOutput(1, "Failure [INSTALL_FAILED_INSUFFICIENT_STORAGE]", "")
                else -> ok("Success")
            }
        }
        val result = PrivilegedInstallLogic.installWithSession(
            PrivilegedInstallLogic.KIND_ROOT_APK, shell, listOf(base), null, null, "root_unavailable", "no root",
        )
        assertEquals("INSTALL_FAILED_INSUFFICIENT_STORAGE", result.getString("error_code"))
        assertFalse(shell.scripts.any { it.startsWith("pm install-commit") })
        assertEquals("pm install-abandon 5", shell.scripts.last())
    }

    @Test
    fun reportsUnavailableShellAndInvalidInputs() {
        val dir = tempDir()
        val base = apk(dir, "app.apk")
        val unavailable = FakeShell { null }
        val result = PrivilegedInstallLogic.installWithSession(
            PrivilegedInstallLogic.KIND_ROOT_APK, unavailable, listOf(base), "t", null, "root_unavailable", "no root",
        )
        assertEquals("root_unavailable", result.getString("error_code"))

        val untouched = FakeShell { ok("Success") }
        val invalid = PrivilegedInstallLogic.installWithSession(
            PrivilegedInstallLogic.KIND_ROOT_APK,
            untouched,
            listOf(File(dir, "missing.apk")),
            "t",
            null,
            "root_unavailable",
            "no root",
        )
        assertEquals("invalid_artifact", invalid.getString("error_code"))
        assertTrue(untouched.scripts.isEmpty())

        val noSession = FakeShell { PrivilegedInstallLogic.CommandOutput(1, "", "Error: failed") }
        val failedCreate = PrivilegedInstallLogic.installWithSession(
            PrivilegedInstallLogic.KIND_ROOT_APK, noSession, listOf(base), null, null, "root_unavailable", "no root",
        )
        assertEquals("failure", failedCreate.getString("status"))
        assertEquals(1, noSession.scripts.size)
    }

    @Test
    fun mapsShizukuStatus() {
        val ready = PrivilegedInstallLogic.mapShizukuStatus(true, true, false, true, uid = 2000, version = 13)
        assertEquals("ready", ready.state)
        assertTrue(ready.ready)
        assertNull(PrivilegedInstallLogic.shizukuUnavailable(ready))
        assertEquals(2000, ready.toJson().getInt("uid"))

        val needsPermission = PrivilegedInstallLogic.mapShizukuStatus(true, false, false, true)
        assertEquals("permission_required", needsPermission.state)
        assertEquals("shizuku_permission_required", PrivilegedInstallLogic.shizukuUnavailable(needsPermission)?.first)

        val denied = PrivilegedInstallLogic.mapShizukuStatus(true, false, true, true)
        assertEquals("permission_denied", denied.state)

        val stopped = PrivilegedInstallLogic.mapShizukuStatus(false, false, false, true, uid = 0)
        assertEquals("not_running", stopped.state)
        assertTrue(stopped.toJson().isNull("uid"))

        val missing = PrivilegedInstallLogic.mapShizukuStatus(false, false, false, false)
        assertEquals("not_installed", missing.state)
        assertFalse(missing.toJson().getBoolean("ready"))
        assertEquals("shizuku_not_installed", PrivilegedInstallLogic.shizukuUnavailable(missing)?.first)
    }

    @Test
    fun normalizesInstallerPreference() {
        assertEquals("system", PrivilegedInstallLogic.normalizeInstallerMethod(null))
        assertEquals("system", PrivilegedInstallLogic.normalizeInstallerMethod("System"))
        assertEquals("root", PrivilegedInstallLogic.normalizeInstallerMethod("Root"))
        assertEquals("shizuku", PrivilegedInstallLogic.normalizeInstallerMethod(" shizuku "))
        assertEquals("system", PrivilegedInstallLogic.normalizeInstallerMethod("bogus"))
    }

    @Test
    fun deletesOnlyStagedFilesInsideStagingRoots() {
        val data = tempDir()
        val getter = File(data, "getter")
        val dist = File(getter, "var/cache/distfiles")
        val legacy = File(getter, "downloads")
        val roots = PrivilegedInstallLogic.stagingRoots(getter)

        val staged = apk(File(dist, "task-1"), "app.apk")
        val outcome = PrivilegedInstallLogic.deleteStagedArtifact(staged.path, roots)
        assertTrue(outcome.deleted)
        assertFalse(staged.exists())
        assertFalse("empty task dir removed", File(dist, "task-1").exists())
        assertTrue("staging root kept", dist.exists())

        val legacyStaged = apk(File(legacy, "task-2"), "mod.zip")
        apk(File(legacy, "task-2"), "other.bin")
        assertTrue(PrivilegedInstallLogic.deleteStagedArtifact(legacyStaged.path, roots).deleted)
        assertTrue("non-empty task dir kept", File(legacy, "task-2").exists())

        val config = File(getter, "etc").apply { mkdirs() }.let { File(it, "make.conf").apply { writeText("x") } }
        assertEquals("outside_staging", PrivilegedInstallLogic.deleteStagedArtifact(config.path, roots).reason)
        assertTrue(config.exists())

        val outside = File(data, "outside.apk").apply { writeText("x") }
        assertEquals("outside_staging", PrivilegedInstallLogic.deleteStagedArtifact(outside.path, roots).reason)
        assertTrue(outside.exists())

        dist.mkdirs()
        val traversal = dist.path + "/../../../../outside.apk"
        assertEquals("outside_staging", PrivilegedInstallLogic.deleteStagedArtifact(traversal, roots).reason)
        assertTrue(outside.exists())

        val sibling = File(getter, "var/cache/distfiles-evil").apply { mkdirs() }
        val siblingFile = File(sibling, "a.apk").apply { writeText("x") }
        assertEquals("outside_staging", PrivilegedInstallLogic.deleteStagedArtifact(siblingFile.path, roots).reason)

        val link = File(dist, "link.apk")
        try {
            Files.createSymbolicLink(link.toPath(), outside.toPath())
            assertEquals("outside_staging", PrivilegedInstallLogic.deleteStagedArtifact(link.path, roots).reason)
            assertTrue(outside.exists())
        } catch (_: Exception) {
            // Symlinks unsupported on this filesystem.
        }

        assertEquals("outside_staging", PrivilegedInstallLogic.deleteStagedArtifact(dist.path, roots).reason)
        assertEquals("not_absolute", PrivilegedInstallLogic.deleteStagedArtifact("var/cache/distfiles/a.apk", roots).reason)
        assertEquals("missing", PrivilegedInstallLogic.deleteStagedArtifact(File(dist, "gone.apk").path, roots).reason)
        val subdir = File(dist, "task-dir").apply { mkdirs() }
        assertEquals("not_a_file", PrivilegedInstallLogic.deleteStagedArtifact(subdir.path, roots).reason)
    }

    @Test
    fun verifiesExpectedPackageNameAgainstApkManifest() {
        assertNull(InstallLogic.verifyExpectedPackageName(null, "com.example.app"))
        assertNull(InstallLogic.verifyExpectedPackageName("   ", "com.example.app"))
        assertNull(InstallLogic.verifyExpectedPackageName("com.inklin.qrcodescanner", "com.inklin.qrcodescanner"))

        val missing = InstallLogic.verifyExpectedPackageName("com.inklin.qrcodescanner", null)
        assertTrue(missing != null && missing.contains("Could not read package name"))

        val mismatch = InstallLogic.verifyExpectedPackageName("com.inklin.qrcodescanner", "com.evil.spoof")
        assertTrue(mismatch != null && mismatch.contains("com.evil.spoof") && mismatch.contains("com.inklin.qrcodescanner"))
    }
}
