package net.xzos.upgradeall

import java.io.ByteArrayOutputStream
import java.io.InputStream
import java.net.InetSocketAddress
import java.net.Socket
import java.net.URI
import java.util.Base64
import org.json.JSONArray
import org.json.JSONObject

/**
 * Pure WebDAV helpers and a small raw-socket HTTP client for Settings → Data
 * backup & restore (replaces the legacy sardine-based CloudBackupManager).
 * No Android framework dependencies, so it is covered by JVM unit tests.
 */
object WebDavLogic {
    const val DEFAULT_FILENAME: String = "upgradeall-backup.json"
    const val PASSWORD_REF: String = "webdav.password"
    const val MAX_DOWNLOAD_BYTES: Int = 8 * 1024 * 1024
    private val PROPFIND_BODY = "<?xml version=\"1.0\" encoding=\"utf-8\"?><propfind xmlns=\"DAV:\"><prop><resourcetype/></prop></propfind>".toByteArray()
    private const val TIMEOUT_MS = 20_000

    /** Mirrors Dart `DeviceRegistry.tokenRefFor`. */
    fun tokenRef(id: String): String =
        "remote.device_" + id.lowercase().map { c ->
            if (c in 'a'..'z' || c in '0'..'9' || c == '_') c else '_'
        }.joinToString("") + ".token"

    fun normalizeFilename(raw: String?): String {
        val name = raw?.trim().orEmpty()
        if (name.isEmpty()) return DEFAULT_FILENAME
        require(!name.contains('/') && !name.contains('\\') && name != "." && name != "..") {
            "Backup filename must not contain path separators"
        }
        return name
    }

    /** Joins server URL, remote folder and optional file name. */
    fun buildUrl(serverUrl: String, remotePath: String?, filename: String? = null): String {
        val base = serverUrl.trim()
        require(base.isNotEmpty()) { "WebDAV server URL is empty" }
        val uri = URI(base)
        val scheme = uri.scheme?.lowercase()
        require(scheme == "http" || scheme == "https") {
            "WebDAV server URL must start with http:// or https://"
        }
        require(!uri.host.isNullOrEmpty()) { "WebDAV server URL has no host" }
        val sb = StringBuilder(base.trimEnd('/'))
        val segments = remotePath.orEmpty().trim().split('/').filter { it.isNotBlank() }
        for (segment in segments) {
            require(segment != "." && segment != "..") { "Remote folder must not contain '.' or '..'" }
            sb.append('/').append(encodeSegment(segment))
        }
        if (filename != null) {
            sb.append('/').append(encodeSegment(normalizeFilename(filename)))
        } else {
            sb.append('/')
        }
        return sb.toString()
    }

    fun encodeSegment(segment: String): String {
        val bytes = segment.toByteArray(Charsets.UTF_8)
        val sb = StringBuilder()
        for (b in bytes) {
            val c = b.toInt() and 0xff
            val ch = c.toChar()
            if (ch in 'a'..'z' || ch in 'A'..'Z' || ch in '0'..'9' || ch in "-._~") {
                sb.append(ch)
            } else {
                sb.append('%').append(String.format("%02X", c))
            }
        }
        return sb.toString()
    }

    fun basicAuthHeader(username: String?, password: String?): String? {
        if (username.isNullOrEmpty() && password.isNullOrEmpty()) return null
        val raw = (username.orEmpty() + ":" + password.orEmpty()).toByteArray(Charsets.UTF_8)
        return "Basic " + Base64.getEncoder().encodeToString(raw)
    }

    /** Extracts non-directory file names from a PROPFIND multistatus body. */
    fun parsePropfindFiles(xml: String, folderUrl: String): List<String> {
        val hrefRegex = Regex(
            "<(?:[A-Za-z0-9_.-]+:)?href\\s*>([^<]*)</(?:[A-Za-z0-9_.-]+:)?href\\s*>",
            RegexOption.IGNORE_CASE,
        )
        val responseRegex = Regex(
            "<(?:[A-Za-z0-9_.-]+:)?response[\\s>][\\s\\S]*?</(?:[A-Za-z0-9_.-]+:)?response\\s*>",
            RegexOption.IGNORE_CASE,
        )
        val folderPath = try {
            URI(folderUrl).path.orEmpty().trimEnd('/')
        } catch (_: Exception) {
            ""
        }
        val names = LinkedHashSet<String>()
        for (block in responseRegex.findAll(xml)) {
            val text = block.value
            val href = hrefRegex.find(text)?.groupValues?.get(1)?.trim() ?: continue
            val path = try {
                val decoded = URI(href).path ?: href
                decoded
            } catch (_: Exception) {
                href
            }
            if (href.endsWith("/") || text.contains("<collection", ignoreCase = true) &&
                path.trimEnd('/') == folderPath
            ) {
                continue
            }
            if (path.trimEnd('/') == folderPath) continue
            val name = path.trimEnd('/').substringAfterLast('/')
            if (name.isNotEmpty()) names.add(name)
        }
        return names.toList()
    }

    fun result(
        ok: Boolean,
        message: String,
        status: Int? = null,
        errorCode: String? = null,
        extra: Map<String, Any?> = emptyMap(),
    ): JSONObject {
        val json = JSONObject().put("ok", ok).put("message", message)
        if (status != null) json.put("status", status)
        if (errorCode != null) json.put("error_code", errorCode)
        for ((k, v) in extra) json.put(k, v ?: JSONObject.NULL)
        return json
    }

    fun describeStatus(status: Int): Pair<String, String> = when (status) {
        401 -> "Authentication failed: check the WebDAV username and password." to "unauthorized"
        403 -> "Access denied by the WebDAV server." to "forbidden"
        404 -> "Not found on the WebDAV server." to "not_found"
        405 -> "The server does not allow this WebDAV method." to "method_not_allowed"
        507 -> "The WebDAV server is out of storage space." to "insufficient_storage"
        else -> "WebDAV server returned HTTP $status." to "http_$status"
    }

    // ---- Minimal HTTP/1.1 client -------------------------------------------
    // HttpURLConnection rejects WebDAV verbs such as PROPFIND and MKCOL
    // ("Invalid HTTP method"), so requests go over a raw socket.

    private class HttpResponse(val status: Int, val headers: Map<String, String>, val body: ByteArray)

    private fun readLine(input: InputStream): String? {
        val out = ByteArrayOutputStream()
        while (true) {
            val b = input.read()
            if (b < 0) return if (out.size() == 0) null else String(out.toByteArray(), Charsets.ISO_8859_1)
            if (b == '\n'.code) break
            if (b != '\r'.code) out.write(b)
            if (out.size() > 64 * 1024) throw IllegalStateException("HTTP header line too long")
        }
        return String(out.toByteArray(), Charsets.ISO_8859_1)
    }

    private fun readChunked(input: InputStream): ByteArray {
        val out = ByteArrayOutputStream()
        while (true) {
            val line = readLine(input) ?: break
            val size = line.substringBefore(';').trim().toIntOrNull(16) ?: break
            if (size == 0) break
            if (out.size() + size > MAX_DOWNLOAD_BYTES) {
                throw IllegalStateException("The WebDAV response is too large.")
            }
            var remaining = size
            val buffer = ByteArray(16 * 1024)
            while (remaining > 0) {
                val n = input.read(buffer, 0, minOf(buffer.size, remaining))
                if (n < 0) throw java.io.EOFException("Unexpected end of chunked body")
                out.write(buffer, 0, n)
                remaining -= n
            }
            readLine(input) // CRLF after chunk
        }
        return out.toByteArray()
    }

    private fun request(
        url: String,
        method: String,
        auth: String?,
        body: ByteArray? = null,
        extraHeaders: Map<String, String> = emptyMap(),
        redirectsLeft: Int = 5,
    ): HttpResponse {
        val uri = URI(url)
        val https = uri.scheme.equals("https", ignoreCase = true)
        val port = if (uri.port > 0) uri.port else if (https) 443 else 80
        val socket: Socket = if (https) {
            javax.net.ssl.SSLSocketFactory.getDefault().createSocket()
        } else {
            Socket()
        }
        try {
            socket.connect(InetSocketAddress(uri.host, port), TIMEOUT_MS)
            socket.soTimeout = TIMEOUT_MS
            if (socket is javax.net.ssl.SSLSocket) {
                val params = socket.sslParameters
                params.endpointIdentificationAlgorithm = "HTTPS"
                socket.sslParameters = params
                socket.startHandshake()
                if (!javax.net.ssl.HttpsURLConnection.getDefaultHostnameVerifier().verify(uri.host, socket.session)) {
                    throw javax.net.ssl.SSLPeerUnverifiedException("Hostname verification failed for ${uri.host}")
                }
            }
            val path = (uri.rawPath?.takeIf { it.isNotEmpty() } ?: "/") +
                (uri.rawQuery?.let { "?$it" } ?: "")
            val hostHeader = if (uri.port > 0) "${uri.host}:$port" else uri.host
            val head = StringBuilder()
            head.append(method).append(' ').append(path).append(" HTTP/1.1\r\n")
            head.append("Host: ").append(hostHeader).append("\r\n")
            head.append("User-Agent: UpgradeAll\r\n")
            head.append("Connection: close\r\n")
            head.append("Accept: */*\r\n")
            if (auth != null) head.append("Authorization: ").append(auth).append("\r\n")
            for ((k, v) in extraHeaders) head.append(k).append(": ").append(v).append("\r\n")
            if (body != null) head.append("Content-Length: ").append(body.size).append("\r\n")
            else if (method == "PUT" || method == "MKCOL" || method == "PROPFIND") head.append("Content-Length: 0\r\n")
            head.append("\r\n")
            val output = socket.getOutputStream()
            output.write(head.toString().toByteArray(Charsets.ISO_8859_1))
            if (body != null) output.write(body)
            output.flush()

            val input = java.io.BufferedInputStream(socket.getInputStream())
            var statusLine = readLine(input) ?: throw java.io.IOException("Empty response from server")
            var status: Int
            val headers = HashMap<String, String>()
            while (true) {
                status = statusLine.split(' ').getOrNull(1)?.toIntOrNull()
                    ?: throw java.io.IOException("Malformed HTTP status line")
                headers.clear()
                while (true) {
                    val line = readLine(input) ?: break
                    if (line.isEmpty()) break
                    val idx = line.indexOf(':')
                    if (idx > 0) headers[line.substring(0, idx).trim().lowercase()] = line.substring(idx + 1).trim()
                }
                if (status != 100) break
                statusLine = readLine(input) ?: throw java.io.IOException("Empty response from server")
            }
            val noBody = method == "HEAD" || status == 204 || status == 304
            val responseBody = when {
                noBody -> ByteArray(0)
                headers["transfer-encoding"]?.lowercase()?.contains("chunked") == true -> readChunked(input)
                headers["content-length"] != null -> {
                    val length = headers["content-length"]!!.trim().toLongOrNull()
                        ?: throw java.io.IOException("Invalid Content-Length header")
                    if (length < 0) throw java.io.IOException("Invalid Content-Length header")
                    if (length > MAX_DOWNLOAD_BYTES) throw IllegalStateException("The WebDAV response is too large.")
                    val out = ByteArrayOutputStream()
                    val buffer = ByteArray(16 * 1024)
                    var remaining = length
                    while (remaining > 0) {
                        val n = input.read(buffer, 0, minOf(buffer.size.toLong(), remaining).toInt())
                        if (n < 0) throw java.io.EOFException("Unexpected end of WebDAV response body")
                        out.write(buffer, 0, n)
                        remaining -= n
                    }
                    out.toByteArray()
                }
                else -> readLimited(input)
            }
            if (status in listOf(301, 302, 307, 308) && redirectsLeft > 0) {
                val location = headers["location"]
                if (location != null) {
                    val nextUri = uri.resolve(location)
                    val nextScheme = nextUri.scheme?.lowercase()
                    if ((nextScheme == "http" || nextScheme == "https") && !nextUri.host.isNullOrEmpty()) {
                        val nextAuth = if (sameOrigin(uri, nextUri)) auth else null
                        return request(nextUri.toString(), method, nextAuth, body, extraHeaders, redirectsLeft - 1)
                    }
                }
            }
            return HttpResponse(status, headers, responseBody)
        } finally {
            try {
                socket.close()
            } catch (_: Exception) {
            }
        }
    }

    private fun effectivePort(uri: URI): Int =
        if (uri.port > 0) uri.port else if (uri.scheme.equals("https", ignoreCase = true)) 443 else 80

    private fun sameOrigin(a: URI, b: URI): Boolean =
        a.scheme.equals(b.scheme, ignoreCase = true) &&
            a.host.equals(b.host, ignoreCase = true) &&
            effectivePort(a) == effectivePort(b)

    private fun readLimited(input: InputStream?): ByteArray {
        if (input == null) return ByteArray(0)
        val out = ByteArrayOutputStream()
        val buffer = ByteArray(16 * 1024)
        input.use { stream ->
            while (true) {
                val n = stream.read(buffer)
                if (n < 0) break
                if (out.size() + n > MAX_DOWNLOAD_BYTES) {
                    throw IllegalStateException("The WebDAV response is too large.")
                }
                out.write(buffer, 0, n)
            }
        }
        return out.toByteArray()
    }

    private fun failure(e: Exception): JSONObject = result(
        ok = false,
        message = when (e) {
            is java.net.UnknownHostException -> "Cannot resolve the WebDAV server host."
            is java.net.SocketTimeoutException -> "The WebDAV server did not respond in time."
            is java.net.ConnectException -> "Cannot connect to the WebDAV server."
            is javax.net.ssl.SSLException -> "TLS error connecting to the WebDAV server: ${e.message}"
            is IllegalArgumentException -> e.message ?: "Invalid WebDAV settings."
            else -> e.message ?: "WebDAV request failed."
        },
        errorCode = "network_error",
    )

    /** PROPFIND Depth 1 on the folder; creates nothing. */
    fun test(serverUrl: String, path: String?, username: String?, password: String?): JSONObject = try {
        val folder = buildUrl(serverUrl, path)
        val response = request(
            folder,
            "PROPFIND",
            basicAuthHeader(username, password),
            body = PROPFIND_BODY,
            extraHeaders = mapOf("Depth" to "1", "Content-Type" to "application/xml; charset=utf-8"),
        )
        val status = response.status
        if (status in 200..299) {
            val body = String(response.body, Charsets.UTF_8)
            val files = parsePropfindFiles(body, folder)
            result(
                true,
                "Connected. ${files.size} file(s) in the remote folder.",
                status,
                extra = mapOf("files" to JSONArray(files)),
            )
        } else if (status == 404) {
            result(
                true,
                "Connected, but the remote folder does not exist yet. It is created on the first backup.",
                status,
                extra = mapOf("files" to JSONArray()),
            )
        } else {
            val (message, code) = describeStatus(status)
            result(false, message, status, code)
        }
    } catch (e: Exception) {
        failure(e)
    }

    fun list(serverUrl: String, path: String?, username: String?, password: String?): JSONObject =
        test(serverUrl, path, username, password)

    private fun ensureFolder(serverUrl: String, path: String?, auth: String?) {
        val segments = path.orEmpty().trim().split('/').filter { it.isNotBlank() }
        for (i in 1..segments.size) {
            val partial = segments.subList(0, i).joinToString("/")
            val folder = buildUrl(serverUrl, partial)
            request(folder, "MKCOL", auth)
        }
    }

    fun upload(
        serverUrl: String,
        path: String?,
        filename: String?,
        username: String?,
        password: String?,
        content: String,
    ): JSONObject = try {
        val auth = basicAuthHeader(username, password)
        val target = buildUrl(serverUrl, path, filename ?: DEFAULT_FILENAME)
        fun put(): Int =
            request(
                target,
                "PUT",
                auth,
                body = content.toByteArray(Charsets.UTF_8),
                extraHeaders = mapOf("Content-Type" to "application/json; charset=utf-8"),
            ).status
        var status = put()
        if (status == 404 || status == 409) {
            ensureFolder(serverUrl, path, auth)
            status = put()
        }
        if (status in 200..299) {
            result(
                true,
                "Backup uploaded as ${normalizeFilename(filename)}.",
                status,
                extra = mapOf("bytes" to content.toByteArray(Charsets.UTF_8).size),
            )
        } else {
            val (message, code) = describeStatus(status)
            result(false, message, status, code)
        }
    } catch (e: Exception) {
        failure(e)
    }

    fun download(
        serverUrl: String,
        path: String?,
        filename: String?,
        username: String?,
        password: String?,
    ): JSONObject = try {
        val target = buildUrl(serverUrl, path, filename ?: DEFAULT_FILENAME)
        val response = request(target, "GET", basicAuthHeader(username, password))
        val status = response.status
        if (status in 200..299) {
            val body = String(response.body, Charsets.UTF_8)
            result(
                true,
                "Downloaded ${normalizeFilename(filename)}.",
                status,
                extra = mapOf("content" to body),
            )
        } else {
            val (message, code) = describeStatus(status)
            result(
                false,
                if (status == 404) "No backup named ${normalizeFilename(filename)} on the WebDAV server." else message,
                status,
                code,
            )
        }
    } catch (e: Exception) {
        failure(e)
    }
}
