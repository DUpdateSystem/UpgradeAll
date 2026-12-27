package net.xzos.upgradeall

import android.database.sqlite.SQLiteDatabase
import java.io.File

internal data class PreparedLegacyRoomImport(
    val found: Boolean,
    val databasePath: String?,
    val message: String,
) {
    fun toMethodChannelResult(): Map<String, Any?> = mapOf(
        "found" to found,
        "database_path" to databasePath,
        "message" to message,
    )
}

internal fun interface CopiedDatabaseCheckpointer {
    fun checkpoint(database: File)
}

internal class LegacyRoomImportPreparer(
    private val checkpointer: CopiedDatabaseCheckpointer = AndroidSqliteCopiedDatabaseCheckpointer(),
) {
    fun prepare(source: File, destination: File, getterDataDir: File): PreparedLegacyRoomImport {
        require(source.canonicalFile != destination.canonicalFile)
        clean(destination)
        if (!pending(source, getterDataDir)) {
            return PreparedLegacyRoomImport(
                found = false,
                databasePath = null,
                message = if (source.exists()) "Legacy Room database already imported" else "No legacy Room database found",
            )
        }

        try {
            copySqliteTriplet(source, destination)
            checkpointer.checkpoint(destination)
        } catch (error: Exception) {
            clean(destination)
            throw error
        }

        return PreparedLegacyRoomImport(
            found = true,
            databasePath = destination.absolutePath,
            message = "Legacy Room database prepared",
        )
    }

    fun <T> consume(destination: File, requested: String?, import: () -> T): T {
        require(requested == destination.absolutePath) { "Expected the prepared Room copy" }
        return try {
            import()
        } finally {
            clean(destination)
        }
    }

    fun clean(destination: File) {
        SQLITE_SUFFIXES.forEach { suffix ->
            val file = File(destination.path + suffix)
            check(!file.exists() || file.delete()) { "Cannot remove legacy migration scratch file" }
        }
        destination.parentFile?.delete() // Only succeeds when empty.
    }

    private fun copySqliteTriplet(source: File, destination: File) {
        destination.parentFile?.mkdirs()
        SQLITE_SUFFIXES.forEach { suffix ->
            val sourceFile = File(source.path + suffix)
            val destinationFile = File(destination.path + suffix)
            if (sourceFile.exists()) {
                sourceFile.copyTo(destinationFile)
            }
        }
    }

    companion object {
        const val DATABASE_NAME = "app_metadata_database.db"
        private val SQLITE_SUFFIXES = listOf("", "-wal", "-shm", "-journal")

        // Getter publishes the stamp last. A report alone can also describe a failure.
        fun pending(source: File, getterDataDir: File): Boolean = source.exists() &&
            !File(getterDataDir, "var/lib/getter/migrations/legacy-room-v17").isFile
    }
}

internal class AndroidSqliteCopiedDatabaseCheckpointer : CopiedDatabaseCheckpointer {
    override fun checkpoint(database: File) {
        val db = SQLiteDatabase.openDatabase(
            database.path,
            null,
            SQLiteDatabase.OPEN_READWRITE,
        )
        try {
            db.rawQuery("PRAGMA wal_checkpoint(FULL)", null).use { cursor ->
                check(cursor.moveToFirst() && cursor.getInt(0) == 0 && cursor.getInt(1) == cursor.getInt(2)) {
                    "Incomplete legacy WAL checkpoint"
                }
            }
            db.rawQuery("PRAGMA journal_mode=DELETE", null).use { cursor ->
                check(cursor.moveToFirst() && cursor.getString(0).equals("delete", ignoreCase = true)) {
                    "Legacy database still requires a WAL"
                }
            }
            db.rawQuery("PRAGMA quick_check", null).use { cursor ->
                check(cursor.moveToFirst() && cursor.getString(0) == "ok") { "Invalid legacy database copy" }
            }
        } finally {
            db.close()
        }
    }
}
