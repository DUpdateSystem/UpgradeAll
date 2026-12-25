package net.xzos.upgradeall

import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder
import android.util.Log
import androidx.core.app.NotificationCompat
import androidx.core.app.ServiceCompat
import androidx.core.content.ContextCompat
import org.json.JSONObject

/**
 * Foreground service that keeps active downloads/installs alive and shows a
 * silent progress notification on the `download_progress` channel (M3).
 *
 * Flutter reports the active task state through the host bridge
 * (`foregroundService.sync`); the service stops itself when nothing is active.
 */
class DownloadForegroundService : Service() {
    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val state = synchronized(lock) { latest }
        if (intent?.action == ACTION_STOP || !state.running) {
            stopForegroundAndSelf()
            return START_NOT_STICKY
        }
        try {
            UpdateNotifications.ensureChannels(this)
            val notification = buildNotification(state)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                ServiceCompat.startForeground(
                    this,
                    UpdateNotifications.ID_DOWNLOAD_FOREGROUND,
                    notification,
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_DATA_SYNC,
                )
            } else {
                startForeground(UpdateNotifications.ID_DOWNLOAD_FOREGROUND, notification)
            }
            synchronized(lock) { foreground = true }
        } catch (e: Exception) {
            // Includes ForegroundServiceStartNotAllowedException on Android 12+.
            Log.w(TAG, "cannot promote download service to foreground", e)
            synchronized(lock) {
                foreground = false
                lastError = e.javaClass.simpleName
            }
            stopSelf()
        }
        return START_NOT_STICKY
    }

    /** Android 15 dataSync time limit: stop cleanly instead of crashing. */
    override fun onTimeout(startId: Int, fgsType: Int) {
        stopForegroundAndSelf()
    }

    override fun onDestroy() {
        synchronized(lock) { foreground = false }
        super.onDestroy()
    }

    private fun stopForegroundAndSelf() {
        try {
            ServiceCompat.stopForeground(this, ServiceCompat.STOP_FOREGROUND_REMOVE)
        } catch (_: Exception) {
        }
        synchronized(lock) { foreground = false }
        stopSelf()
    }

    private fun buildNotification(state: ForegroundTaskState): android.app.Notification {
        val names = UpdateNotificationFormatter.updatesBody(state.labels)
        val percent = state.percent
        val text = when {
            names.isNotEmpty() && percent != null -> "$names · $percent%"
            names.isNotEmpty() -> names
            percent != null -> "$percent%"
            else -> "Working…"
        }
        return NotificationCompat.Builder(this, UpdateNotifications.CHANNEL_DOWNLOADS)
            .setSmallIcon(android.R.drawable.stat_sys_download)
            .setContentTitle(UpdateNotificationFormatter.downloadTitle(state.activeCount))
            .setContentText(text)
            .setContentIntent(UpdateNotifications.openAppIntent(this, UpdateNotifications.DESTINATION_TASKS))
            .setProgress(100, percent ?: 0, percent == null)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setSilent(true)
            .setCategory(NotificationCompat.CATEGORY_PROGRESS)
            .setForegroundServiceBehavior(NotificationCompat.FOREGROUND_SERVICE_IMMEDIATE)
            .build()
    }

    companion object {
        private const val TAG = "UpgradeAllDownloadFgs"
        const val ACTION_STOP: String = "net.xzos.upgradeall.DOWNLOAD_SERVICE_STOP"
        private val lock = Any()
        private var latest = ForegroundTaskState(0, null, emptyList())
        private var foreground = false
        private var lastError: String? = null

        /** Records [state] and starts, updates or stops the service. Never throws. */
        fun sync(context: Context, state: ForegroundTaskState): JSONObject {
            val app = context.applicationContext
            synchronized(lock) {
                latest = state
                lastError = null
            }
            if (!state.running) {
                try {
                    app.stopService(Intent(app, DownloadForegroundService::class.java))
                } catch (e: Exception) {
                    Log.w(TAG, "stopService failed", e)
                }
                return statusJson()
            }
            val isForeground = synchronized(lock) { foreground }
            try {
                if (isForeground) {
                    // Already in the foreground: deliver the update directly.
                    app.startService(Intent(app, DownloadForegroundService::class.java))
                } else {
                    ContextCompat.startForegroundService(
                        app,
                        Intent(app, DownloadForegroundService::class.java),
                    )
                }
            } catch (e: Exception) {
                Log.w(TAG, "cannot start download foreground service", e)
                synchronized(lock) { lastError = e.javaClass.simpleName }
            }
            return statusJson()
        }

        fun statusJson(): JSONObject = synchronized(lock) {
            JSONObject()
                .put("running", foreground)
                .put("active_count", latest.activeCount)
                .put("percent", latest.percent ?: JSONObject.NULL)
                .put("notifications_allowed", true)
                .also { if (lastError != null) it.put("error", lastError) }
        }
    }
}
