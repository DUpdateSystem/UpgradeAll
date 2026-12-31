package net.xzos.upgradeall

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.database.sqlite.SQLiteDatabase
import android.net.Uri
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File

/**
 * Uninstalling UpgradeAll and clearing its caches on Android.
 *
 * Cache clearing removes the contents of the app cache directories and
 * getter's HTTP/API cache and unused downloaded packages. It never touches
 * getter's main database, configuration, tracked apps or sources.
 */
class AppMaintenance(private val activity: Activity) {
    private val context: Context get() = activity.applicationContext

    fun register(messenger: BinaryMessenger) {
        MethodChannel(messenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "uninstallSelf" -> {
                    try {
                        val intent = Intent(
                            Intent.ACTION_DELETE,
                            Uri.parse("package:${context.packageName}"),
                        )
                        activity.startActivity(intent)
                        result.success(null)
                    } catch (error: Exception) {
                        result.error("maintenance.uninstall_failed", error.message, null)
                    }
                }
                "cacheSize" -> Thread {
                    val size = cacheSize()
                    activity.runOnUiThread { result.success(size) }
                }.start()
                "clearCache" -> {
                    val protectedIds =
                        (call.argument<List<String>>("protected_task_ids") ?: emptyList()).toSet()
                    Thread {
                        try {
                            clearCache(protectedIds)
                            val size = cacheSize()
                            activity.runOnUiThread { result.success(size) }
                        } catch (error: Exception) {
                            activity.runOnUiThread {
                                result.error("maintenance.clear_cache_failed", error.message, null)
                            }
                        }
                    }.start()
                }
                else -> result.notImplemented()
            }
        }
    }

    private val getterDir: File get() = File(context.filesDir, "getter")

    private fun cacheRoots(): List<File> =
        listOfNotNull(context.cacheDir, context.externalCacheDir) +
            listOfNotNull(context.codeCacheDir)

    private fun getterCacheDb(): File = File(getterDir, "cache.db")

    private fun getterDownloadDirs(): List<File> =
        listOf(File(getterDir, "var/cache/distfiles"), File(getterDir, "downloads"))

    private fun getterOtherCacheDirs(): List<File> =
        listOf(File(getterDir, "var/cache/getter"))

    private fun sizeOf(file: File?): Long {
        if (file == null || !file.exists()) return 0
        if (file.isFile) return file.length()
        return file.listFiles()?.sumOf { sizeOf(it) } ?: 0
    }

    fun cacheSize(): Long {
        var total = cacheRoots().sumOf { sizeOf(it) }
        val db = getterCacheDb()
        total += sizeOf(db) + sizeOf(File(db.path + "-wal")) + sizeOf(File(db.path + "-journal"))
        total += getterDownloadDirs().sumOf { sizeOf(it) }
        total += getterOtherCacheDirs().sumOf { sizeOf(it) }
        return total
    }

    private fun deleteContents(dir: File?) {
        dir?.listFiles()?.forEach { it.deleteRecursively() }
    }

    private fun clearGetterApiCache() {
        val db = getterCacheDb()
        if (!db.isFile) return
        try {
            SQLiteDatabase.openDatabase(db.path, null, SQLiteDatabase.OPEN_READWRITE).use { sqlite ->
                sqlite.execSQL("DELETE FROM provider_responses")
                sqlite.execSQL("DELETE FROM evaluated_packages")
                sqlite.execSQL("VACUUM")
            }
        } catch (_: Exception) {
            // Leave the cache database alone if it cannot be opened safely.
        }
    }

    fun clearCache(protectedTaskIds: Set<String>) {
        cacheRoots().forEach { deleteContents(it) }
        clearGetterApiCache()
        val recentCutoff = System.currentTimeMillis() - RECENT_GRACE_MS
        for (dir in getterDownloadDirs()) {
            dir.listFiles()?.forEach { entry ->
                if (entry.name in protectedTaskIds) return@forEach
                if (entry.lastModified() >= recentCutoff) return@forEach
                entry.deleteRecursively()
            }
        }
        getterOtherCacheDirs().forEach { it.deleteRecursively() }
    }

    companion object {
        const val CHANNEL = "net.xzos.upgradeall/maintenance"
        private const val RECENT_GRACE_MS = 2 * 60 * 1000L
    }
}
