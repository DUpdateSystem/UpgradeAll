package net.xzos.upgradeall

import org.json.JSONArray
import org.json.JSONObject

/** A tracked package as listed by getter startup. */
data class BackgroundCheckTarget(
    val packageId: String,
    val name: String?,
    val installedVersion: String?,
    val pinVersion: String?,
    val repositoryId: String?,
)

/** Outcome of one background update check. */
data class BackgroundCheckSummary(
    val checked: Int,
    val failed: Int,
    val updates: List<Pair<String, String>>,
    val error: String? = null,
) {
    val updateCount: Int get() = updates.size

    /** Retry only when nothing could be checked although packages exist. */
    val shouldRetry: Boolean get() = checked == 0 && failed > 0

    fun toJson(): JSONObject = JSONObject()
        .put("checked", checked)
        .put("failed", failed)
        .put("update_count", updateCount)
        .put(
            "updates",
            JSONArray(
                updates.map { (id, name) ->
                    JSONObject().put("package_id", id).put("name", name)
                },
            ),
        )
        .also { if (error != null) it.put("error", error) }
}

/** Pure helpers for the background update check (JVM-testable). */
object BackgroundCheckLogic {
    const val STATUS_UPDATE_AVAILABLE: String = "update_available"

    /** Parses the getter `startup` envelope and lists enabled tracked apps. */
    fun parseStartupTargets(envelopeJson: String): List<BackgroundCheckTarget> {
        val envelope = JSONObject(envelopeJson)
        if (!envelope.optBoolean("ok", false)) {
            val message = envelope.optJSONObject("error")?.optString("message")
            throw IllegalStateException(message?.takeIf { it.isNotBlank() } ?: "getter startup failed")
        }
        val apps = envelope.optJSONObject("data")?.optJSONArray("apps") ?: JSONArray()
        val targets = mutableListOf<BackgroundCheckTarget>()
        for (index in 0 until apps.length()) {
            val app = apps.optJSONObject(index) ?: continue
            val id = app.optString("package_id").takeIf { it.isNotBlank() } ?: continue
            targets.add(
                BackgroundCheckTarget(
                    packageId = id,
                    name = optionalString(app, "name"),
                    installedVersion = optionalString(app, "installed_version"),
                    pinVersion = optionalString(app, "pin_version"),
                    repositoryId = optionalString(app, "repository_id"),
                ),
            )
        }
        return targets
    }

    /** Runtime request for `update_check_package_issue_action` (same call the UI uses). */
    fun updateCheckRequest(dataDir: String, target: BackgroundCheckTarget): String {
        val payload = JSONObject().put("package_id", target.packageId)
        target.repositoryId?.let { payload.put("repository_id", it) }
        target.installedVersion?.let { payload.put("installed_version", it) }
        target.pinVersion?.let { payload.put("pin_version", it) }
        return JSONObject()
            .put("data_dir", dataDir)
            .put("operation", "update_check_package_issue_action")
            .put("payload", payload)
            .toString()
    }

    fun startupRequest(dataDir: String): String = JSONObject()
        .put("data_dir", dataDir)
        .put(
            "scan_options",
            JSONObject().put("include_system_apps", false).put("include_self", false),
        )
        .toString()

    /**
     * Returns true when the runtime check envelope reports an available update.
     * Throws [IllegalStateException] when the envelope is an error.
     */
    fun isUpdateAvailable(envelopeJson: String): Boolean {
        val envelope = JSONObject(envelopeJson)
        if (!envelope.optBoolean("ok", false)) {
            val message = envelope.optJSONObject("error")?.optString("message")
            throw IllegalStateException(message?.takeIf { it.isNotBlank() } ?: "update check failed")
        }
        val status = envelope.optJSONObject("data")?.optJSONObject("update")?.optString("status")
        return status == STATUS_UPDATE_AVAILABLE || status == "available"
    }

    fun displayName(target: BackgroundCheckTarget): String =
        target.name?.takeIf { it.isNotBlank() }
            ?: target.packageId.substringAfterLast('/').ifBlank { target.packageId }

    private fun optionalString(json: JSONObject, key: String): String? {
        if (!json.has(key) || json.isNull(key)) return null
        return json.optString(key).takeIf { it.isNotBlank() }
    }
}

/** Text for update and download notifications (JVM-testable). */
object UpdateNotificationFormatter {
    const val MAX_NAMES: Int = 3

    fun updatesTitle(count: Int): String =
        if (count == 1) "1 update available" else "$count updates available"

    /** "App A, App B, App C and 2 more" */
    fun updatesBody(names: List<String>, maxNames: Int = MAX_NAMES): String {
        if (names.isEmpty()) return ""
        val shown = names.take(maxNames)
        val rest = names.size - shown.size
        val joined = shown.joinToString(", ")
        return if (rest > 0) "$joined and $rest more" else joined
    }

    fun downloadTitle(activeCount: Int): String =
        if (activeCount == 1) "1 download or install in progress" else "$activeCount downloads or installs in progress"

    /** Overall percentage across active tasks, or null when unknown. */
    fun overallPercent(progress: List<Pair<Long, Long?>>): Int? {
        var current = 0L
        var total = 0L
        for ((done, size) in progress) {
            if (size == null || size <= 0L) return null
            current += done.coerceIn(0L, size)
            total += size
        }
        if (total <= 0L) return null
        return ((current * 100L) / total).toInt().coerceIn(0, 100)
    }
}

/** Snapshot of active download/install tasks reported by Flutter. */
data class ForegroundTaskState(
    val activeCount: Int,
    val percent: Int?,
    val labels: List<String>,
) {
    val running: Boolean get() = activeCount > 0

    companion object {
        fun fromArgs(args: Map<*, *>): ForegroundTaskState {
            val count = (args["active_count"] as? Number)?.toInt() ?: 0
            val percent = (args["percent"] as? Number)?.toInt()?.coerceIn(0, 100)
            val labels = (args["labels"] as? List<*>)
                ?.filterIsInstance<String>()
                ?.filter { it.isNotBlank() }
                ?: emptyList()
            return ForegroundTaskState(count.coerceAtLeast(0), percent, labels)
        }
    }
}
