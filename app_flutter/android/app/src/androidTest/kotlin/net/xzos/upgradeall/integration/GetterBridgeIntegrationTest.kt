package net.xzos.upgradeall.integration

import android.content.Context
import android.content.pm.ApplicationInfo
import androidx.test.ext.junit.runners.AndroidJUnit4
import androidx.test.platform.app.InstrumentationRegistry
import java.io.File
import java.net.InetAddress
import java.net.ServerSocket
import java.util.UUID
import java.util.concurrent.atomic.AtomicInteger
import net.xzos.upgradeall.getter.NativeLib
import org.json.JSONArray
import org.json.JSONObject
import org.junit.After
import org.junit.Assert.*
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith

/** Exercises the shipped Flutter app's real Kotlin -> JNI -> Rust getter bridge. */
@RunWith(AndroidJUnit4::class)
class GetterBridgeIntegrationTest {
    private val CRLF = String(charArrayOf(Char(13), Char(10)))
    private lateinit var context: Context
    private lateinit var root: File
    private lateinit var nativeLib: NativeLib

    @Before
    fun setUp() {
        context = InstrumentationRegistry.getInstrumentation().targetContext
        root = File(context.cacheDir, "getter-integration-" + UUID.randomUUID())
        assertTrue(root.mkdirs())
        nativeLib = NativeLib()
        val initialized = success(nativeLib.initializeBridge(context))
        assertTrue(initialized.toString(), initialized.getBoolean("initialized"))
        if (InstrumentationRegistry.getArguments().getString("expectRelease") == "true") {
            assertEquals("net.xzos.upgradeall", context.packageName)
            assertEquals(
                "Expected the non-debuggable release application",
                0,
                context.applicationInfo.flags and ApplicationInfo.FLAG_DEBUGGABLE,
            )
        }
        assertEquals(0, start().getJSONArray("apps").length())
        assertTrue(File(root, "main.db").isFile)
    }

    @After
    fun tearDown() {
        if (::root.isInitialized) root.deleteRecursively()
    }

    @Test
    fun tracksPackageAndChecksLocalRelease() {
        val server = ServerSocket(0, 10, InetAddress.getByName("127.0.0.1"))
        val requests = AtomicInteger()
        val port = server.localPort
        val worker = Thread {
            while (!server.isClosed) {
                try {
                    server.accept().use { socket ->
                        socket.soTimeout = 10000
                        val input = socket.getInputStream().bufferedReader()
                        input.readLine()
                        while (true) {
                            val line = input.readLine() ?: break
                            if (line.isEmpty()) break
                        }
                        requests.incrementAndGet()
                        val asset = JSONObject()
                            .put("name", "example.apk")
                            .put("browser_download_url", "http://127.0.0.1:" + port + "/example.apk")
                            .put("size", 4)
                        val body = JSONArray().put(
                            JSONObject()
                                .put("tag_name", "v2.0.0")
                                .put("draft", false)
                                .put("prerelease", false)
                                .put("assets", JSONArray().put(asset)),
                        ).toString().toByteArray(Charsets.UTF_8)
                        val output = socket.getOutputStream()
                        output.write(
                            listOf(
                                "HTTP/1.1 200 OK",
                                "Content-Type: application/json",
                                "Content-Length: " + body.size,
                                "Connection: close",
                                "",
                                "",
                            ).joinToString(CRLF)
                                .toByteArray(Charsets.US_ASCII),
                        )
                        output.write(body)
                        output.flush()
                    }
                } catch (error: Exception) {
                    if (!server.isClosed) throw RuntimeException(error)
                }
            }
        }
        worker.isDaemon = true
        worker.start()
        try {
            val id = "generic/local-example"
            addAndTrack(
                id,
                """
                local github_releases = require("luaclass.github_releases")
                local result = github_releases.release_candidates {
                  owner = "example",
                  repo = "example",
                  api_base_url = "http://127.0.0.1:PORT",
                  web_base_url = "http://127.0.0.1:PORT",
                  apk_only = true,
                }
                return package_version {
                  name = "Local integration example",
                  source_priority = { "github" },
                  updates = result.candidates,
                }
                """.trimIndent().replace("PORT", port.toString()),
            )
            val update = check(id)
            assertEquals(update.toString(), "update_available", update.getString("status"))
            assertTrue(
                update.toString(),
                selectedVersion(update) in listOf("v2.0.0", "2.0.0"),
            )
            assertTrue("The native bridge must fetch the release fixture", requests.get() > 0)
            val current = check(id, "2.0.0")
            assertEquals(current.toString(), "up_to_date", current.getString("status"))
        } finally {
            server.close()
            worker.join(2000)
        }
    }

    @Test
    fun tracksGithubAndroidPackageOverVerifiedHttps() {
        // The same Lua entry point and HTTPS/JNI path used by GitHub Android packages.
        val id = "android/app/net.xzos.upgradeall.integration"
        addAndTrack(
            id,
            """
            local github_android_apk = require("luaclass.github_android_apk")
            return github_android_apk.package {
              name = "UpgradeAll integration",
              owner = "DUpdateSystem",
              repo = "UpgradeAll",
              asset = { include = "UpgradeAll_.*apk" },
            }
            """.trimIndent(),
        )
        val verifier = context.classLoader.loadClass(
            "org.rustls.platformverifier.CertificateVerifier",
        )
        assertNotNull(verifier)

        var lastResponse = ""
        for (attempt in 1..3) {
            lastResponse = nativeLib.runtimeOperation(checkPayload(id, "0.0.1").toString())
            val envelope = JSONObject(lastResponse)
            if (envelope.optBoolean("ok", false)) {
                val update = envelope.getJSONObject("data").getJSONObject("update")
                if (update.optString("status") == "update_available") {
                    assertTrue(update.toString(), selectedVersion(update).isNotBlank())
                    return
                }
            }
            val fatal = listOf("native verifier", "permission_required", "certificate")
            if (fatal.any { lastResponse.contains(it, ignoreCase = true) }) break
            // Transient network failures may be retried; verifier failures must fail CI.
            if (attempt < 3) Thread.sleep(2000L * attempt)
        }
        fail("Native HTTPS update check failed: " + lastResponse)
    }

    private fun start(): JSONObject = success(
        nativeLib.startup(
            context,
            JSONObject()
                .put("data_dir", root.absolutePath)
                .put(
                    "scan_options",
                    JSONObject()
                        .put("include_system_apps", false)
                        .put("include_self", false),
                )
                .toString(),
        ),
    )

    private fun addAndTrack(id: String, lua: String) {
        val packageDir = File(root, "repo/local/" + id)
        assertTrue(packageDir.mkdirs())
        File(packageDir, "metadata.jsonc").writeText(
            JSONObject()
                .put("type", "generic")
                .put("generic", JSONObject().put("id", id.substringAfterLast('/')))
                .put("platforms", JSONArray().put("android"))
                .put(
                    "lua",
                    JSONObject().put(
                        "9999.lua",
                        JSONObject().put(
                            "permission",
                            JSONArray().put("allow_free_network"),
                        ),
                    ),
                )
                .toString(),
        )
        File(packageDir, "9999.lua").writeText("#!/bin/upa-lua v1" + Char(10) + lua + Char(10))
        writeFile(
            "etc/portage/repos.conf",
            "[local]" + Char(10) + "location = repo/local" + Char(10) + "priority = 100" + Char(10),
        )
        for (permission in listOf(
            "allow_free_network",
            "source:github",
            "network:host:api.github.com",
            "network:host:github.com",
        )) {
            rpc("permissions.grant", JSONObject().put("id", permission))
        }
        val repositories = rpc("repo.list").getJSONArray("repositories")
        assertTrue(
            repositories.toString(),
            (0 until repositories.length()).any {
                repositories.getJSONObject(it).getString("id") == "local"
            },
        )
        rpc("world.add", JSONObject().put("atom", id + "::local"))
        val entries = rpc("world.list").getJSONArray("entries")
        assertEquals(entries.toString(), 1, entries.length())
        assertEquals(id, entries.getJSONObject(0).getString("package_id"))
        val apps = start().getJSONArray("apps")
        assertEquals(apps.toString(), 1, apps.length())
        assertEquals(id, apps.getJSONObject(0).getString("package_id"))
    }

    private fun writeFile(path: String, content: String) {
        val file = File(root, path)
        file.parentFile?.mkdirs()
        file.writeText(content)
    }

    private fun checkPayload(id: String, installed: String): JSONObject = JSONObject()
        .put("data_dir", root.absolutePath)
        .put("operation", "update_check_package_issue_action")
        .put(
            "payload",
            JSONObject()
                .put("package_id", id)
                .put("repository_id", "local")
                .put("installed_version", installed),
        )

    private fun check(id: String, installed: String = "1.0.0"): JSONObject =
        success(nativeLib.runtimeOperation(checkPayload(id, installed).toString()))
            .getJSONObject("update")

    private fun selectedVersion(update: JSONObject): String =
        update.getJSONObject("selected").getJSONObject("candidate").getString("version")

    private fun rpc(method: String, params: JSONObject = JSONObject()): JSONObject {
        val raw = nativeLib.jsonRpc(
            root.absolutePath,
            JSONObject()
                .put("jsonrpc", "2.0")
                .put("id", 1)
                .put("method", method)
                .put("params", params)
                .toString(),
        )
        val response = JSONObject(raw)
        assertFalse(raw, response.has("error"))
        return response.getJSONObject("result")
    }

    private fun success(raw: String): JSONObject {
        val response = JSONObject(raw)
        assertTrue(raw, response.optBoolean("ok", false))
        return response.getJSONObject("data")
    }
}
