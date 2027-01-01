package net.xzos.upgradeall

import com.sun.net.httpserver.HttpServer
import java.net.InetSocketAddress
import java.util.concurrent.ConcurrentHashMap
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test

class WebDavLogicTest {
    private lateinit var server: HttpServer
    private lateinit var base: String
    private val files = ConcurrentHashMap<String, ByteArray>()
    private val folders = ConcurrentHashMap.newKeySet<String>()
    private var expectedAuth: String? = null

    @Before
    fun start() {
        server = HttpServer.create(InetSocketAddress("127.0.0.1", 0), 0)
        server.createContext("/") { exchange ->
            val auth = exchange.requestHeaders.getFirst("Authorization")
            val path = exchange.requestURI.path
            val code: Int
            var body = ByteArray(0)
            if (expectedAuth != null && auth != expectedAuth) {
                code = 401
            } else {
                when (exchange.requestMethod) {
                    "MKCOL" -> {
                        folders.add(path.trimEnd('/'))
                        code = 201
                    }
                    "PUT" -> {
                        val parent = path.substringBeforeLast('/')
                        if (parent.isNotEmpty() && !folders.contains(parent)) {
                            code = 409
                        } else {
                            files[path] = exchange.requestBody.readBytes()
                            code = 201
                        }
                    }
                    "GET" -> {
                        val data = files[path]
                        if (data == null) {
                            code = 404
                        } else {
                            body = data
                            code = 200
                        }
                    }
                    "PROPFIND" -> {
                        val folder = path.trimEnd('/')
                        if (folder.isNotEmpty() && !folders.contains(folder)) {
                            code = 404
                        } else {
                            val sb = StringBuilder("<?xml version=\"1.0\"?><d:multistatus xmlns:d=\"DAV:\">")
                            sb.append("<d:response><d:href>$folder/</d:href><d:propstat><d:prop><d:resourcetype><d:collection/></d:resourcetype></d:prop></d:propstat></d:response>")
                            for (name in files.keys.filter { it.substringBeforeLast('/') == folder }.sorted()) {
                                sb.append("<d:response><d:href>$name</d:href></d:response>")
                            }
                            sb.append("</d:multistatus>")
                            body = sb.toString().toByteArray()
                            code = 207
                        }
                    }
                    else -> code = 405
                }
            }
            if (body.isEmpty()) {
                exchange.sendResponseHeaders(code, -1)
            } else {
                exchange.sendResponseHeaders(code, body.size.toLong())
                exchange.responseBody.use { it.write(body) }
            }
            exchange.close()
        }
        server.start()
        base = "http://127.0.0.1:${server.address.port}/dav"
    }

    @After
    fun stop() {
        server.stop(0)
    }

    @Test
    fun buildsUrlsAndRejectsTraversal() {
        assertEquals("https://dav.example.com/a/b/", WebDavLogic.buildUrl("https://dav.example.com/a/", "/b/"))
        assertEquals(
            "https://dav.example.com/UpgradeAll/my%20backup.json",
            WebDavLogic.buildUrl("https://dav.example.com", "UpgradeAll", "my backup.json"),
        )
        assertEquals(
            "https://dav.example.com/upgradeall-backup.json",
            WebDavLogic.buildUrl("https://dav.example.com/", "", ""),
        )
        assertFails { WebDavLogic.buildUrl("ftp://example.com", "") }
        assertFails { WebDavLogic.buildUrl("https://example.com", "../etc") }
        assertFails { WebDavLogic.normalizeFilename("a/b.json") }
    }

    @Test
    fun basicAuthOnlyWhenCredentialsPresent() {
        assertNull(WebDavLogic.basicAuthHeader("", null))
        assertEquals("Basic YWxpY2U6czNjcmV0", WebDavLogic.basicAuthHeader("alice", "s3cret"))
    }

    @Test
    fun uploadsCreatesFolderListsAndDownloads() {
        val upload = WebDavLogic.upload(base, "UpgradeAll", null, null, null, "{\"format\":\"x\"}")
        assertTrue(upload.getString("message"), upload.getBoolean("ok"))

        val list = WebDavLogic.test(base, "UpgradeAll", null, null)
        assertTrue(list.getBoolean("ok"))
        val names = list.getJSONArray("files")
        assertEquals(1, names.length())
        assertEquals("upgradeall-backup.json", names.getString(0))

        val download = WebDavLogic.download(base, "UpgradeAll", null, null, null)
        assertTrue(download.getBoolean("ok"))
        assertEquals("{\"format\":\"x\"}", download.getString("content"))
    }

    @Test
    fun missingFolderIsReportedAsConnectedAndMissingFileFails() {
        val test = WebDavLogic.test(base, "missing", null, null)
        assertTrue(test.getBoolean("ok"))
        assertEquals(404, test.getInt("status"))

        val download = WebDavLogic.download(base, "missing", "none.json", null, null)
        assertFalse(download.getBoolean("ok"))
        assertEquals("not_found", download.getString("error_code"))
    }

    @Test
    fun wrongCredentialsReportUnauthorized() {
        expectedAuth = WebDavLogic.basicAuthHeader("alice", "pw")
        val bad = WebDavLogic.test(base, "", "alice", "wrong")
        assertFalse(bad.getBoolean("ok"))
        assertEquals("unauthorized", bad.getString("error_code"))
        val good = WebDavLogic.test(base, "", "alice", "pw")
        // Root folder of the test server is "/dav", which was never created.
        assertTrue(good.getBoolean("ok"))
    }

    @Test
    fun unreachableServerFailsGracefully() {
        val result = WebDavLogic.test("http://127.0.0.1:1/", "", null, null)
        assertFalse(result.getBoolean("ok"))
        assertEquals("network_error", result.getString("error_code"))
    }

    @Test
    fun parsesNamespacedPropfind() {
        val xml = """
            <D:multistatus xmlns:D="DAV:">
              <D:response><D:href>/dav/UpgradeAll/</D:href><D:propstat><D:prop><D:resourcetype><D:collection/></D:resourcetype></D:prop></D:propstat></D:response>
              <D:response><D:href>/dav/UpgradeAll/a.json</D:href></D:response>
              <D:response><D:href>/dav/UpgradeAll/b%20c.json</D:href></D:response>
            </D:multistatus>
        """.trimIndent()
        assertEquals(
            listOf("a.json", "b c.json"),
            WebDavLogic.parsePropfindFiles(xml, "http://h/dav/UpgradeAll/"),
        )
    }

    @Test
    fun tokenRefMatchesDartConvention() {
        assertEquals("remote.device_remote_1.token", WebDavLogic.tokenRef("remote_1"))
        assertEquals("remote.device_pc_1.token", WebDavLogic.tokenRef("PC-1"))
    }


    @Test
    fun crossOriginRedirectStripsBasicAuthAndSameOriginKeepsIt() {
        val targetServer = HttpServer.create(InetSocketAddress("127.0.0.1", 0), 0)
        var targetReceivedAuth: String? = "UNSET"
        targetServer.createContext("/") { exchange ->
            targetReceivedAuth = exchange.requestHeaders.getFirst("Authorization")
            val body = "{\"ok\":true}".toByteArray()
            exchange.sendResponseHeaders(200, body.size.toLong())
            exchange.responseBody.use { it.write(body) }
            exchange.close()
        }
        targetServer.start()

        val redirectServer = HttpServer.create(InetSocketAddress("127.0.0.1", 0), 0)
        var sameOriginReceivedAuth: String? = "UNSET"
        redirectServer.createContext("/cross/") { exchange ->
            exchange.responseHeaders.add(
                "Location",
                "http://127.0.0.1:${targetServer.address.port}/stolen.json",
            )
            exchange.sendResponseHeaders(302, -1)
            exchange.close()
        }
        redirectServer.createContext("/same/") { exchange ->
            exchange.responseHeaders.add("Location", "/final/backup.json")
            exchange.sendResponseHeaders(302, -1)
            exchange.close()
        }
        redirectServer.createContext("/final/") { exchange ->
            sameOriginReceivedAuth = exchange.requestHeaders.getFirst("Authorization")
            val body = "{\"same\":true}".toByteArray()
            exchange.sendResponseHeaders(200, body.size.toLong())
            exchange.responseBody.use { it.write(body) }
            exchange.close()
        }
        redirectServer.start()
        try {
            val cross = WebDavLogic.download(
                "http://127.0.0.1:${redirectServer.address.port}/cross",
                "",
                "backup.json",
                "alice",
                "secret-pw",
            )
            assertTrue(cross.getString("message"), cross.getBoolean("ok"))
            assertNull("Cross-origin redirect must not forward Basic Auth", targetReceivedAuth)

            val same = WebDavLogic.download(
                "http://127.0.0.1:${redirectServer.address.port}/same",
                "",
                "backup.json",
                "alice",
                "secret-pw",
            )
            assertTrue(same.getString("message"), same.getBoolean("ok"))
            assertEquals(WebDavLogic.basicAuthHeader("alice", "secret-pw"), sameOriginReceivedAuth)
        } finally {
            redirectServer.stop(0)
            targetServer.stop(0)
        }
    }

    @Test
    fun truncatedContentLengthResponseFailsInsteadOfReturningPartialBody() {
        val rawSocket = java.net.ServerSocket(0, 1, java.net.InetAddress.getByName("127.0.0.1"))
        val worker = Thread {
            rawSocket.accept().use { client ->
                val reader = client.getInputStream().bufferedReader()
                while (true) {
                    val line = reader.readLine() ?: break
                    if (line.isEmpty()) break
                }
                val out = client.getOutputStream()
                out.write(
                    (
                        "HTTP/1.1 200 OK\r\n" +
                            "Content-Length: 100\r\n" +
                            "Connection: close\r\n\r\n" +
                            "{\"truncated\":"
                        ).toByteArray(Charsets.ISO_8859_1),
                )
                out.flush()
            }
        }
        worker.start()
        try {
            val res = WebDavLogic.download(
                "http://127.0.0.1:${rawSocket.localPort}",
                "",
                "backup.json",
                null,
                null,
            )
            assertFalse("Truncated response must not succeed", res.getBoolean("ok"))
            assertEquals("network_error", res.getString("error_code"))
        } finally {
            worker.join(5_000)
            rawSocket.close()
        }
    }

    @Test
    fun chunkedResponseDownloadsCleanly() {
        val rawSocket = java.net.ServerSocket(0, 1, java.net.InetAddress.getByName("127.0.0.1"))
        val payload = "{\"format\":\"upgradeall-getter-backup\",\"version\":1}"
        val worker = Thread {
            rawSocket.accept().use { client ->
                val reader = client.getInputStream().bufferedReader()
                while (true) {
                    val line = reader.readLine() ?: break
                    if (line.isEmpty()) break
                }
                val p1 = payload.substring(0, 15)
                val p2 = payload.substring(15)
                val out = client.getOutputStream()
                out.write(
                    (
                        "HTTP/1.1 200 OK\r\n" +
                            "Transfer-Encoding: chunked\r\n" +
                            "Connection: close\r\n\r\n" +
                            "${p1.length.toString(16)}\r\n$p1\r\n" +
                            "${p2.length.toString(16)}\r\n$p2\r\n" +
                            "0\r\n\r\n"
                        ).toByteArray(Charsets.ISO_8859_1),
                )
                out.flush()
            }
        }
        worker.start()
        try {
            val res = WebDavLogic.download(
                "http://127.0.0.1:${rawSocket.localPort}",
                "",
                "backup.json",
                null,
                null,
            )
            assertTrue(res.getString("message"), res.getBoolean("ok"))
            assertEquals(payload, res.getString("content"))
        } finally {
            worker.join(5_000)
            rawSocket.close()
        }
    }

    private fun assertFails(block: () -> Unit) {
        try {
            block()
            throw AssertionError("expected IllegalArgumentException")
        } catch (_: IllegalArgumentException) {
        }
    }
}
