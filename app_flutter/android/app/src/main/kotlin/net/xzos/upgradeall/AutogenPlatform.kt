package net.xzos.upgradeall

import android.content.Context
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import java.io.File
import org.json.JSONArray
import org.json.JSONObject

/**
 * Platform helpers for the Flutter Autogen UI.
 *
 * - Lists installed Android apps (label + package name) for the package picker,
 *   mirroring legacy UPA's PackageManager.getInstalledApplications scan.
 * - Writes GitLab Android APK autogen packages. getter owns GitHub autogen but
 *   exposes no GitLab autogen operation, so the generated package directory is
 *   written here using the same layout getter's legacy Room import produces for
 *   GitLab apps, then registered/tracked in getter's text state.
 */
object AutogenPlatform {
    fun listInstalledApps(context: Context, includeSystemApps: Boolean): String {
        val pm = context.packageManager
        @Suppress("DEPRECATION")
        val apps = pm.getInstalledApplications(PackageManager.GET_META_DATA)
        val self = context.packageName
        val items = JSONArray()
        val seen = HashSet<String>()
        for (info in apps) {
            if (info.packageName == self) continue
            val system = info.flags and ApplicationInfo.FLAG_SYSTEM != 0 &&
                info.flags and ApplicationInfo.FLAG_UPDATED_SYSTEM_APP == 0
            if (system && !includeSystemApps) continue
            if (!seen.add(info.packageName)) continue
            val label = try {
                pm.getApplicationLabel(info).toString()
            } catch (e: Exception) {
                info.packageName
            }
            items.put(
                JSONObject()
                    .put("package_name", info.packageName)
                    .put("label", label)
                    .put("system", system),
            )
        }
        return JSONObject().put("apps", items).toString()
    }

    private data class RepoTarget(val alias: String, val location: File, val packagesSubdir: String?)

    private fun reposConfFiles(dataDir: File): List<File> {
        val files = mutableListOf<File>()
        val main = File(dataDir, "etc/portage/repos.conf")
        if (main.isFile) files.add(main)
        val dir = File(dataDir, "etc/portage/repos.conf")
        if (dir.isDirectory) {
            dir.listFiles()?.filter { it.isFile }?.sortedBy { it.name }?.let { files.addAll(it) }
        }
        return files
    }

    private fun resolveTarget(dataDir: File): RepoTarget {
        var markerAlias: String? = null
        val sections = LinkedHashMap<String, MutableMap<String, String>>()
        for (file in reposConfFiles(dataDir)) {
            var pendingMarker = false
            var current: String? = null
            for (raw in file.readLines()) {
                val line = raw.trim()
                if (line == "# getter-autogen-target") {
                    pendingMarker = true
                    continue
                }
                if (line.isEmpty() || line.startsWith("#")) continue
                if (line.startsWith("[") && line.endsWith("]")) {
                    current = line.substring(1, line.length - 1).trim()
                    sections.getOrPut(current) { LinkedHashMap() }
                    if (pendingMarker) markerAlias = current
                    pendingMarker = false
                    continue
                }
                pendingMarker = false
                val eq = line.indexOf('=')
                if (eq > 0 && current != null) {
                    sections[current]!![line.substring(0, eq).trim()] = line.substring(eq + 1).trim()
                }
            }
        }
        val alias = markerAlias ?: "autogen"
        val section = sections[alias]
        val locationText = section?.get("location")?.takeIf { it.isNotEmpty() }
        val location = if (locationText == null) {
            File(dataDir, "repo/$alias")
        } else if (locationText.startsWith("/")) {
            File(locationText)
        } else {
            File(dataDir, locationText)
        }
        if (alias != "autogen" && !location.isDirectory) {
            throw IllegalStateException("custom autogen target repository '$alias' does not exist")
        }
        val subdir = section?.get("packages-subdir")?.trim('/')?.takeIf { it.isNotEmpty() }
        return RepoTarget(alias, location, subdir)
    }

    private fun ensureRepoRegistered(dataDir: File, target: RepoTarget) {
        for (file in reposConfFiles(dataDir)) {
            if (file.readLines().any { it.trim() == "[" + target.alias + "]" }) return
        }
        val main = File(dataDir, "etc/portage/repos.conf")
        main.parentFile?.mkdirs()
        val existing = if (main.isFile) main.readText() else ""
        val sb = StringBuilder(existing)
        if (existing.isNotEmpty() && !existing.endsWith("\n")) sb.append("\n")
        if (existing.isNotBlank()) sb.append("\n")
        sb.append("[").append(target.alias).append("]\n")
        sb.append("location = ").append(target.location.absolutePath).append("\n")
        sb.append("priority = -1\n")
        sb.append("auto-sync = no\n")
        main.writeText(sb.toString())
    }

    private fun atomPackageId(line: String): String? {
        var text = line.trim()
        if (text.isEmpty() || text.startsWith("#")) return null
        val repoIdx = text.indexOf("::")
        if (repoIdx >= 0) text = text.substring(0, repoIdx)
        text = text.trim()
        if (text.startsWith("@")) return null
        return text.ifEmpty { null }
    }

    private fun track(dataDir: File, alias: String, packageId: String) {
        val world = File(dataDir, "var/lib/portage/world")
        val disabled = File(dataDir, "etc/portage/sets/disabled")
        val autogenSet = File(dataDir, "etc/portage/sets/autogen")
        fun contains(file: File) = file.isFile && file.readLines().any { atomPackageId(it) == packageId }
        if (!contains(world) && !contains(disabled)) {
            world.parentFile?.mkdirs()
            appendLine(world, "$packageId::$alias")
        }
        if (!contains(autogenSet)) {
            autogenSet.parentFile?.mkdirs()
            appendLine(autogenSet, "$packageId::$alias")
        }
    }

    private fun appendLine(file: File, line: String) {
        val existing = if (file.isFile) file.readText() else ""
        val sb = StringBuilder(existing)
        if (existing.isNotEmpty() && !existing.endsWith("\n")) sb.append("\n")
        sb.append(line).append("\n")
        file.writeText(sb.toString())
    }

    private fun safeSegment(value: String, field: String): String {
        val v = value.trim()
        if (v.isEmpty()) throw IllegalArgumentException("missing $field")
        if (v == "." || v == ".." || v.contains('\\') || v.contains('\u0000')) {
            throw IllegalArgumentException("invalid $field")
        }
        return v
    }

    fun writeGitlabPackage(dataDir: File, args: Map<*, *>): String {
        val owner = safeSegment(args["owner"] as? String ?: "", "owner")
        val repo = safeSegment(args["repo"] as? String ?: "", "repo")
        val androidPackage = safeSegment(args["android_package"] as? String ?: "", "android_package")
        if (repo.contains('/') || androidPackage.contains('/')) {
            throw IllegalArgumentException("repository and Android package must not contain '/'")
        }
        val ownerSegments = owner.split('/').map { safeSegment(it, "owner") }
        val displayName = (args["display_name"] as? String)?.trim()?.takeIf { it.isNotEmpty() } ?: repo
        val lua = args["lua"] as? String ?: throw IllegalArgumentException("missing lua")
        val metadata = args["metadata"] as? String ?: throw IllegalArgumentException("missing metadata")

        val target = resolveTarget(dataDir)
        val provider = (args["provider"] as? String)?.trim()?.takeIf { it.isNotEmpty() } ?: "gitlab"
        val supportedProviders = setOf(
            "gitlab", "codeberg", "gitea", "git", "gitee", "bitbucket",
            "azure_devops", "sourceforge", "savannah", "launchpad", "ourproject",
        )
        if (provider !in supportedProviders) {
            throw IllegalArgumentException("unsupported provider " + provider)
        }
        val packageId = if (provider == "git") {
            "git/" + repo
        } else {
            (listOf("android", provider) + ownerSegments + repo + androidPackage).joinToString("/")
        }
        val base = if (target.packagesSubdir != null) File(target.location, target.packagesSubdir) else target.location
        val packageDir = File(base, packageId)
        val canonicalBase = base.canonicalFile
        if (!packageDir.canonicalFile.path.startsWith(canonicalBase.path + File.separator)) {
            throw IllegalArgumentException("invalid package path")
        }
        packageDir.mkdirs()
        File(packageDir, "metadata.jsonc").writeText(metadata)
        File(packageDir, "9999.lua").writeText(lua)
        ensureRepoRegistered(dataDir, target)
        track(dataDir, target.alias, packageId)
        return JSONObject()
            .put("ok", true)
            .put(
                "data",
                JSONObject()
                    .put("operation", "autogen.apply")
                    .put("target_repo_id", target.alias)
                    .put("target_repo_path", target.location.absolutePath)
                    .put("accepted_package_ids", JSONArray().put(packageId))
                    .put(
                        "applied",
                        JSONArray().put(
                            JSONObject()
                                .put("package_id", packageId)
                                .put("output_relative_path", packageId),
                        ),
                    )
                    .put("written", 1)
                    .put("applied_count", 1),
            )
            .toString()
    }
}
