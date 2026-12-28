package net.xzos.upgradeall

import android.content.Context
import androidx.work.BackoffPolicy
import androidx.work.Constraints
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.ExistingWorkPolicy
import androidx.work.NetworkType
import androidx.work.OneTimeWorkRequestBuilder
import androidx.work.PeriodicWorkRequestBuilder
import androidx.work.WorkManager
import androidx.work.workDataOf
import java.util.concurrent.TimeUnit

/** Schedules or cancels the unique periodic background update check. */
object BackgroundCheckScheduler {
    const val PERIODIC_WORK_NAME: String = "upgradeall-background-update-check"
    const val ONE_SHOT_WORK_NAME: String = "upgradeall-background-update-check-now"
    const val KEY_TRIGGER: String = "trigger"
    const val TRIGGER_PERIODIC: String = "periodic"
    const val TRIGGER_MANUAL: String = "manual"

    fun constraints(config: BackgroundCheckConfig): Constraints = Constraints.Builder()
        .setRequiredNetworkType(if (config.wifiOnly) NetworkType.UNMETERED else NetworkType.CONNECTED)
        .setRequiresCharging(config.chargingOnly)
        .setRequiresBatteryNotLow(config.requireBatteryNotLow)
        .build()

    /** Applies [config]: enqueues/updates the periodic work, or cancels it when disabled. */
    fun apply(context: Context, config: BackgroundCheckConfig) {
        val manager = WorkManager.getInstance(context.applicationContext)
        if (!config.enabled) {
            manager.cancelUniqueWork(PERIODIC_WORK_NAME)
            return
        }
        val request = PeriodicWorkRequestBuilder<BackgroundUpdateCheckWorker>(
            config.intervalMinutes,
            TimeUnit.MINUTES,
        )
            // An upgrade should not trigger an immediate check on first launch.
            .setInitialDelay(config.intervalMinutes, TimeUnit.MINUTES)
            .setConstraints(constraints(config))
            .setBackoffCriteria(BackoffPolicy.EXPONENTIAL, 10, TimeUnit.MINUTES)
            .setInputData(workDataOf(KEY_TRIGGER to TRIGGER_PERIODIC))
            .addTag(PERIODIC_WORK_NAME)
            .build()
        manager.enqueueUniquePeriodicWork(
            PERIODIC_WORK_NAME,
            ExistingPeriodicWorkPolicy.UPDATE,
            request,
        )
    }

    /** Enqueues an immediate one-shot check (manual "Run check now"). */
    fun runNow(context: Context) {
        val request = OneTimeWorkRequestBuilder<BackgroundUpdateCheckWorker>()
            .setConstraints(Constraints.Builder().setRequiredNetworkType(NetworkType.CONNECTED).build())
            .setInputData(workDataOf(KEY_TRIGGER to TRIGGER_MANUAL))
            .addTag(ONE_SHOT_WORK_NAME)
            .build()
        WorkManager.getInstance(context.applicationContext)
            .enqueueUniqueWork(ONE_SHOT_WORK_NAME, ExistingWorkPolicy.REPLACE, request)
    }
}
