package net.xzos.upgradeall.getter.platform

import java.util.Locale

enum class RootManagerKind(
    val id: String,
    val binaryPath: String,
    val versionArg: String,
    val fallbackBinaryName: String,
) {
    MAGISK("magisk", "/data/adb/magisk/magisk", "-v", "magisk"),
    KERNELSU("kernelsu", "/data/adb/ksud", "-V", "ksud"),
    APATCH("apatch", "/data/adb/apd", "-V", "apd");

    companion object {
        fun fromId(raw: String?): RootManagerKind? {
            val normalized = raw?.trim()?.lowercase(Locale.ROOT) ?: return null
            return values().firstOrNull { it.id == normalized }
        }
    }
}

data class DetectedRootManager(
    val kind: RootManagerKind,
    val binaryPath: String,
    val version: String? = null,
)

data class RootModuleInfo(
    val moduleId: String,
    val name: String? = null,
    val versionName: String? = null,
    val versionCode: Long? = null,
    val author: String? = null,
    val description: String? = null,
    val enabled: Boolean = true,
    val pendingReboot: Boolean = false,
    val removeMarked: Boolean = false,
)

data class RootCommandResult(
    val exitCode: Int,
    val stdout: String,
    val stderr: String,
)

/**
 * Pure Kotlin helpers for Magisk, KernelSU, and APatch module detection,
 * module.prop parsing, pending-update precedence, and shell-safe commands.
 */
object RootModuleLogic {
    private val MODULE_ID_REGEX = Regex("^[A-Za-z0-9._-]+$")
    private const val MAX_MODULE_ID_LEN = 128

    private const val DETECT_PREFIX = "MANAGER:"
    private const val SRC_PREFIX = "===SRC:"
    private const val SRC_SUFFIX = "==="
    private const val FLAG_PREFIX = "===FLAG:"
    private const val END_MARKER = "===END==="

    fun isSafeModuleId(id: String): Boolean {
        val trimmed = id.trim()
        if (trimmed.isEmpty() || trimmed.length > MAX_MODULE_ID_LEN) {
            return false
        }
        if (trimmed == "." || trimmed == ".." || trimmed.contains("..")) {
            return false
        }
        return MODULE_ID_REGEX.matches(trimmed)
    }

    fun parseModuleProp(
        content: String,
        fallbackModuleId: String,
        pendingReboot: Boolean = false,
        enabled: Boolean = true,
        removeMarked: Boolean = false,
    ): RootModuleInfo? {
        val props = linkedMapOf<String, String>()
        for (rawLine in content.lineSequence()) {
            val line = rawLine.trim()
            if (line.isEmpty() || line.startsWith("#")) {
                continue
            }
            val eqIndex = line.indexOf('=')
            if (eqIndex <= 0) {
                continue
            }
            val key = line.substring(0, eqIndex).trim()
            val value = line.substring(eqIndex + 1).trim()
            if (key.isNotEmpty()) {
                props[key] = value
            }
        }
        val candidateId = props["id"]?.takeIf { it.isNotEmpty() } ?: fallbackModuleId.trim()
        if (!isSafeModuleId(candidateId)) {
            return null
        }
        val name = props["name"]?.takeIf { it.isNotEmpty() }
        val versionName = props["version"]?.takeIf { it.isNotEmpty() }
        val versionCode = props["versionCode"]?.takeIf { it.isNotEmpty() }?.toLongOrNull()
        val author = props["author"]?.takeIf { it.isNotEmpty() }
        val description = props["description"]?.takeIf { it.isNotEmpty() }
        return RootModuleInfo(
            moduleId = candidateId,
            name = name,
            versionName = versionName,
            versionCode = versionCode,
            author = author,
            description = description,
            enabled = enabled,
            pendingReboot = pendingReboot,
            removeMarked = removeMarked,
        )
    }

    /**
     * Merges /data/adb/modules and /data/adb/modules_update.
     * Pending updates in modules_update always take precedence over active
     * entries in modules and set [RootModuleInfo.pendingReboot] = true.
     */
    fun mergeModuleProps(
        activeProps: Map<String, String>,
        pendingUpdateProps: Map<String, String>,
        disabledIds: Set<String> = emptySet(),
        removeIds: Set<String> = emptySet(),
    ): List<RootModuleInfo> {
        val merged = linkedMapOf<String, RootModuleInfo>()
        for ((dirId, content) in activeProps) {
            val parsed = parseModuleProp(
                content = content,
                fallbackModuleId = dirId,
                pendingReboot = false,
                enabled = dirId !in disabledIds,
                removeMarked = dirId in removeIds,
            ) ?: continue
            merged[parsed.moduleId] = parsed.copy(
                enabled = (dirId !in disabledIds) && (parsed.moduleId !in disabledIds),
                removeMarked = (dirId in removeIds) || (parsed.moduleId in removeIds),
            )
        }
        for ((dirId, content) in pendingUpdateProps) {
            val parsed = parseModuleProp(
                content = content,
                fallbackModuleId = dirId,
                pendingReboot = true,
                enabled = dirId !in disabledIds,
                removeMarked = dirId in removeIds,
            ) ?: continue
            merged[parsed.moduleId] = parsed.copy(
                pendingReboot = true,
                enabled = (dirId !in disabledIds) && (parsed.moduleId !in disabledIds),
                removeMarked = (dirId in removeIds) || (parsed.moduleId in removeIds),
            )
        }
        return merged.values.sortedBy { it.moduleId }
    }

    /**
     * Builds a single POSIX sh script executed via su -c that probes
     * Magisk, KernelSU, and APatch binaries by absolute path first.
     */
    fun buildDetectCommand(): String {
        return RootManagerKind.values().joinToString("\n") { kind ->
            val abs = shellSingleQuote(kind.binaryPath)
            val fallback = kind.fallbackBinaryName
            val arg = shellSingleQuote(kind.versionArg)
            val id = kind.id
            listOf(
                "BIN=\"\"",
                "if [ -x $abs ]; then",
                "  BIN=$abs",
                "else",
                "  BIN=\"\$(command -v $fallback 2>/dev/null || true)\"",
                "fi",
                "if [ -n \"\$BIN\" ] && [ -x \"\$BIN\" ]; then",
                "  VER=\"\$(\"\$BIN\" $arg 2>/dev/null | head -n 1 | tr -d '\\r')\"",
                "  printf '" + DETECT_PREFIX + "$id|%s|%s\\n' \"\$BIN\" \"\$VER\"",
                "fi",
            ).joinToString("\n")
        }
    }

    fun parseDetectOutput(stdout: String): List<DetectedRootManager> {
        val found = linkedMapOf<RootManagerKind, DetectedRootManager>()
        for (rawLine in stdout.lineSequence()) {
            val line = rawLine.trim()
            if (!line.startsWith(DETECT_PREFIX)) {
                continue
            }
            val payload = line.removePrefix(DETECT_PREFIX)
            val parts = payload.split('|', limit = 3)
            if (parts.size < 2) {
                continue
            }
            val kind = RootManagerKind.fromId(parts[0]) ?: continue
            val binaryPath = parts[1].trim()
            if (binaryPath.isEmpty() || !binaryPath.startsWith("/")) {
                continue
            }
            val version = parts.getOrNull(2)?.trim()?.takeIf { it.isNotEmpty() }
            found[kind] = DetectedRootManager(kind = kind, binaryPath = binaryPath, version = version)
        }
        return found.values.toList()
    }

    /**
     * Builds a single POSIX sh script executed via su -c that emits
     * module.prop contents and disable/remove markers for both
     * /data/adb/modules and /data/adb/modules_update.
     */
    fun buildListModulesCommand(): String = listOf(
        "for SRC in active:/data/adb/modules update:/data/adb/modules_update; do",
        "  KIND=\"\${SRC%%:*}\"",
        "  BASE=\"\${SRC#*:}\"",
        "  [ -d \"\$BASE\" ] || continue",
        "  for DIR in \"\$BASE\"/*; do",
        "    [ -d \"\$DIR\" ] || continue",
        "    ID=\"\${DIR##*/}\"",
        "    [ -f \"\$DIR/disable\" ] && printf '" + FLAG_PREFIX + "disabled:%s\\n' \"\$ID\"",
        "    [ -f \"\$DIR/remove\" ] && printf '" + FLAG_PREFIX + "remove:%s\\n' \"\$ID\"",
        "    if [ -f \"\$DIR/module.prop\" ]; then",
        "      printf '" + SRC_PREFIX + "%s:%s" + SRC_SUFFIX + "\\n' \"\$KIND\" \"\$ID\"",
        "      cat \"\$DIR/module.prop\"",
        "      printf '\\n" + END_MARKER + "\\n'",
        "    fi",
        "  done",
        "done",
    ).joinToString("\n")

    fun parseListModulesOutput(stdout: String): List<RootModuleInfo> {
        val activeProps = linkedMapOf<String, String>()
        val pendingProps = linkedMapOf<String, String>()
        val disabledIds = linkedSetOf<String>()
        val removeIds = linkedSetOf<String>()

        var currentKind: String? = null
        var currentId: String? = null
        val buffer = StringBuilder()

        fun flush() {
            val kind = currentKind
            val id = currentId
            if (kind != null && id != null && isSafeModuleId(id)) {
                val content = buffer.toString()
                if (kind == "update") {
                    pendingProps[id] = content
                } else if (kind == "active") {
                    activeProps[id] = content
                }
            }
            currentKind = null
            currentId = null
            buffer.setLength(0)
        }

        for (rawLine in stdout.lineSequence()) {
            val line = rawLine.trimEnd('\r')
            if (currentKind != null) {
                if (line == END_MARKER) {
                    flush()
                } else {
                    if (buffer.isNotEmpty()) {
                        buffer.append('\n')
                    }
                    buffer.append(line)
                }
                continue
            }
            if (line.startsWith(FLAG_PREFIX)) {
                val payload = line.removePrefix(FLAG_PREFIX)
                val colon = payload.indexOf(':')
                if (colon > 0) {
                    val flag = payload.substring(0, colon)
                    val id = payload.substring(colon + 1).trim()
                    if (isSafeModuleId(id)) {
                        when (flag) {
                            "disabled" -> disabledIds.add(id)
                            "remove" -> removeIds.add(id)
                        }
                    }
                }
            } else if (line.startsWith(SRC_PREFIX) && line.endsWith(SRC_SUFFIX)) {
                val inner = line.removePrefix(SRC_PREFIX).removeSuffix(SRC_SUFFIX)
                val colon = inner.indexOf(':')
                if (colon > 0) {
                    val kind = inner.substring(0, colon)
                    val id = inner.substring(colon + 1).trim()
                    if ((kind == "active" || kind == "update") && isSafeModuleId(id)) {
                        currentKind = kind
                        currentId = id
                        buffer.setLength(0)
                    }
                }
            }
        }
        flush()

        return mergeModuleProps(
            activeProps = activeProps,
            pendingUpdateProps = pendingProps,
            disabledIds = disabledIds,
            removeIds = removeIds,
        )
    }

    /**
     * Strictly validates a module archive path before handing it to su.
     * Callers must supply the filesystem-resolved [canonicalPath] alongside
     * [rawPath] so symlink/traversal tricks are caught before execution.
     */
    fun validateModuleZipPath(rawPath: String, canonicalPath: String): String {
        require(rawPath.isNotEmpty() && canonicalPath.isNotEmpty()) {
            "Module zip path must not be empty"
        }
        for (candidate in listOf(rawPath, canonicalPath)) {
            require(!candidate.contains('\u0000') && !candidate.contains('\n') && !candidate.contains('\r')) {
                "Module zip path contains forbidden control characters"
            }
            require(candidate.startsWith("/")) {
                "Module zip path must be absolute"
            }
            require(candidate.lowercase(Locale.ROOT).endsWith(".zip")) {
                "Module archive must have a .zip extension"
            }
            require(candidate.split('/').none { it == ".." }) {
                "Module zip path must not contain '..' segments"
            }
        }
        return canonicalPath
    }

    fun shellSingleQuote(value: String): String {
        require(!value.contains('\u0000')) { "Shell argument must not contain NUL bytes" }
        return "'" + value.replace("'", "'\\''") + "'"
    }

    fun buildInstallCommand(
        manager: RootManagerKind,
        binaryPath: String,
        validatedZipPath: String,
    ): String {
        require(binaryPath.startsWith("/") && !binaryPath.contains('\u0000')) {
            "Root manager binary path must be absolute"
        }
        val quotedBin = shellSingleQuote(binaryPath)
        val quotedZip = shellSingleQuote(validatedZipPath)
        return when (manager) {
            RootManagerKind.MAGISK -> "$quotedBin --install-module $quotedZip"
            RootManagerKind.KERNELSU -> "$quotedBin module install $quotedZip"
            RootManagerKind.APATCH -> "$quotedBin module install $quotedZip"
        }
    }
}
