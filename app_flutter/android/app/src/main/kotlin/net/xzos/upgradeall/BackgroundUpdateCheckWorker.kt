package net.xzos.upgradeall

import android.content.Context
import android.util.Log
import androidx.work.CoroutineWorker
import androidx.work.WorkerParameters
import java.io.File
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import net.xzos.upgradeall.getter.NativeLib

/**
 * Background update check (M3): runs getter `startup` to list tracked apps,
 * then the same `update_check_package_issue_action` runtime call the Updates
 * UI uses for each app, and posts an "updates available" notification.
 *
 * The getter runtime is a process-lifetime singleton inside libapi_proxy, so
 * the worker shares it with the Flutter bridge and never tears it down.
 */
class BackgroundUpdateCheckWorker(
    context: Context,
    params: WorkerParameters,
) : CoroutineWorker(context, params) {

    override suspend fun doWork(): Result = withContext(Dispatchers.IO) {
        val trigger = inputData.getString(BackgroundCheckScheduler.KEY_TRIGGER)
            ?: BackgroundCheckScheduler.TRIGGER_PERIODIC
        val source = applicationContext.getDatabasePath(LegacyRoomImportPreparer.DATABASE_NAME)
        if (LegacyRoomImportPreparer.pending(source, File(applicationContext.filesDir, "getter"))) {
            return@withContext Result.success()
        }
        LegacyPreferences.migrate(applicationContext)
        val prefs = BackgroundCheckPreferences(applicationContext)
        val config = prefs.load()
        if (trigger == BackgroundCheckScheduler.TRIGGER_PERIODIC && !config.enabled) {
            return@withContext Result.success()
        }
        val summary = try {
            runCheck()
        } catch (e: LinkageError) {
            Log.w(TAG, "getter native library unavailable", e)
            BackgroundCheckSummary(0, 0, emptyList(), "getter native library unavailable")
        } catch (e: Exception) {
            Log.w(TAG, "background update check failed", e)
            BackgroundCheckSummary(0, 1, emptyList(), e.message ?: e.javaClass.simpleName)
        }
        prefs.recordResult(summary, trigger)
        if (summary.shouldRetry && runAttemptCount < MAX_RETRIES) {
            return@withContext Result.retry()
        }
        if (config.notifyUpdates && summary.updateCount > 0) {
            UpdateNotifications.postUpdatesAvailable(applicationContext, summary.updates.map { it.second })
        }
        if (summary.error != null && summary.checked == 0) Result.failure() else Result.success()
    }

    private fun runCheck(): BackgroundCheckSummary {
        val nativeLib = NativeLib()
        val init = org.json.JSONObject(nativeLib.initializeBridge(applicationContext))
        if (!init.optBoolean("ok", false)) {
            throw IllegalStateException("getter bridge initialization failed")
        }
        val dataDir = File(applicationContext.filesDir, "getter").absolutePath
        val targets = BackgroundCheckLogic.parseStartupTargets(
            nativeLib.startup(applicationContext, BackgroundCheckLogic.startupRequest(dataDir)),
        )
        var checked = 0
        var failed = 0
        val updates = mutableListOf<Pair<String, String>>()
        for (target in targets) {
            if (isStopped) break
            try {
                val envelope = nativeLib.runtimeOperation(
                    BackgroundCheckLogic.updateCheckRequest(dataDir, target),
                )
                val available = BackgroundCheckLogic.isUpdateAvailable(envelope)
                checked++
                if (available) {
                    updates.add(target.packageId to BackgroundCheckLogic.displayName(target))
                }
            } catch (e: Exception) {
                failed++
                Log.i(TAG, "update check failed for ${target.packageId}: ${e.message}")
            }
        }
        return BackgroundCheckSummary(checked, failed, updates)
    }

    companion object {
        private const val TAG = "UpgradeAllBgCheck"
        const val MAX_RETRIES: Int = 3
    }
}
