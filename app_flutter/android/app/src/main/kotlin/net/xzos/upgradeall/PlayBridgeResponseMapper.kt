package net.xzos.upgradeall

import java.util.Locale
import org.json.JSONArray
import org.json.JSONObject

/**
 * Pure-JVM mapper converting [PlayBridgeClient] JSON responses into the
 * GooglePlayBridgeResponse JSON contract expected by getter's Rust host.
 */
object PlayBridgeResponseMapper {
    data class ParsedReleaseRequest(
        val packageName: String,
        val endpointId: String,
        val locale: String?,
        val deviceProfile: String?,
    )

    fun parseReleaseRequest(requestJson: String): ParsedReleaseRequest {
        val obj = JSONObject(requestJson)
        val packageName = obj.optNonBlankString("package_name")
            ?: throw IllegalArgumentException("package_name is required")
        val endpointId = obj.optNonBlankString("endpoint_id") ?: PlayBridgeClient.PROVIDER_ID
        return ParsedReleaseRequest(
            packageName = packageName,
            endpointId = endpointId,
            locale = obj.optNonBlankString("locale"),
            deviceProfile = obj.optNonBlankString("device_profile"),
        )
    }

    fun toGetterBridgeResponse(clientJson: JSONObject): JSONObject {
        if (!clientJson.optBoolean("ok", false)) {
            val status = mapStatus(clientJson.optNonBlankString("error_code"))
            val message = clientJson.optNonBlankString("message")
            return JSONObject()
                .put("status", status)
                .apply {
                    if (message != null) {
                        put("message", message)
                    }
                }
        }

        val files = JSONArray()
        val seenNames = hashSetOf<String>()
        val rawArtifacts = clientJson.optJSONArray("artifacts") ?: JSONArray()
        val ordered = mutableListOf<Pair<Int, JSONObject>>()

        for (index in 0 until rawArtifacts.length()) {
            val artifact = rawArtifacts.optJSONObject(index) ?: continue
            val name = artifact.optNonBlankString("name") ?: continue
            val url = artifact.optNonBlankString("url") ?: continue
            if (!seenNames.add(name)) {
                continue
            }
            val kind = mapFileKind(artifact.optNonBlankString("file_type"))
            val fileObj = JSONObject()
                .put("name", name)
                .put("url", url)
                .put("kind", kind)
                .put("file_name", name)
            val size = artifact.optLong("size", -1L)
            if (size > 0L) {
                fileObj.put("size", size)
            }
            val sha256 = artifact.optNonBlankString("sha256")
            if (sha256 != null) {
                fileObj.put("sha256", sha256)
            }
            ordered += fileKindOrder(kind) to fileObj
        }
        ordered.sortedBy { it.first }.forEach { files.put(it.second) }

        val response = JSONObject()
            .put("status", "ok")
            .put("files", files)
        clientJson.optNonBlankString("title")?.let { response.put("title", it) }
        clientJson.optNonBlankString("version_name")?.let { response.put("version_name", it) }
        if (clientJson.has("version_code") && !clientJson.isNull("version_code")) {
            val versionCode = clientJson.optLong("version_code", 0L)
            if (versionCode > 0L) {
                response.put("version_code", versionCode)
            }
        }
        return response
    }

    fun unavailableResponse(message: String): JSONObject = JSONObject()
        .put("status", "unavailable")
        .put("message", message)

    fun mapStatus(errorCode: String?): String = when (errorCode?.lowercase(Locale.ROOT)) {
        "requires_account",
        "app_not_purchased",
        "unauthorized",
        -> "requires_account"
        "rate_limited" -> "rate_limited"
        "not_found" -> "not_found"
        else -> "unavailable"
    }

    fun mapFileKind(fileType: String?): String = when (fileType?.lowercase(Locale.ROOT)) {
        "base" -> "base"
        "split" -> "split"
        "obb" -> "obb"
        "patch" -> "patch"
        else -> "base"
    }

    private fun fileKindOrder(kind: String): Int = when (kind) {
        "base" -> 0
        "split" -> 1
        "obb" -> 2
        "patch" -> 3
        else -> 4
    }

    private fun JSONObject.optNonBlankString(key: String): String? {
        if (!has(key) || isNull(key)) {
            return null
        }
        val raw = opt(key) as? String ?: return null
        return raw.trim().takeIf { it.isNotEmpty() }
    }
}
