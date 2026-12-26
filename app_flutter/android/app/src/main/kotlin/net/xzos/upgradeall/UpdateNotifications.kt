package net.xzos.upgradeall

import android.Manifest
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.util.Log
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import org.json.JSONObject

/** Notification channels and posting for update and download notifications (M3). */
object UpdateNotifications {
    const val CHANNEL_UPDATES: String = "updates_available"
    const val CHANNEL_DOWNLOADS: String = "download_progress"
    const val ID_UPDATES_AVAILABLE: Int = 3101
    const val ID_DOWNLOAD_FOREGROUND: Int = 3102
    const val EXTRA_OPEN_DESTINATION: String = "net.xzos.upgradeall.OPEN_DESTINATION"
    const val DESTINATION_UPDATES: String = "updates"
    const val DESTINATION_TASKS: String = "tasks"
    private const val TAG = "UpgradeAllNotifications"

    fun ensureChannels(context: Context) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val manager = context.getSystemService(NotificationManager::class.java) ?: return
        manager.createNotificationChannel(
            NotificationChannel(
                CHANNEL_UPDATES,
                "Updates available",
                NotificationManager.IMPORTANCE_DEFAULT,
            ).apply { description = "Shown when a background check finds updates" },
        )
        manager.createNotificationChannel(
            NotificationChannel(
                CHANNEL_DOWNLOADS,
                "Downloads & installs",
                NotificationManager.IMPORTANCE_LOW,
            ).apply {
                description = "Progress of active downloads and installs"
                setSound(null, null)
                enableVibration(false)
            },
        )
    }

    fun permissionGranted(context: Context): Boolean {
        if (Build.VERSION.SDK_INT >= 33 &&
            context.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED
        ) {
            return false
        }
        return try {
            NotificationManagerCompat.from(context).areNotificationsEnabled()
        } catch (_: Exception) {
            false
        }
    }

    fun permissionStatusJson(context: Context, requested: Boolean? = null): JSONObject {
        val runtimeRequired = Build.VERSION.SDK_INT >= 33
        val granted = permissionGranted(context)
        return JSONObject()
            .put("granted", granted)
            .put("runtime_permission_required", runtimeRequired)
            .put("can_request", runtimeRequired && !granted)
            .put("sdk_int", Build.VERSION.SDK_INT)
            .also { if (requested != null) it.put("requested", requested) }
    }

    fun openAppIntent(context: Context, destination: String): PendingIntent {
        val intent = Intent(context, MainActivity::class.java)
            .putExtra(EXTRA_OPEN_DESTINATION, destination)
            .addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP)
        return PendingIntent.getActivity(
            context,
            destination.hashCode(),
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }

    /** Posts the updates-available summary. Returns false (never throws) when not allowed. */
    fun postUpdatesAvailable(context: Context, names: List<String>): Boolean {
        if (names.isEmpty()) return false
        ensureChannels(context)
        if (!permissionGranted(context)) return false
        val body = UpdateNotificationFormatter.updatesBody(names)
        val notification = NotificationCompat.Builder(context, CHANNEL_UPDATES)
            .setSmallIcon(android.R.drawable.stat_sys_download_done)
            .setContentTitle(UpdateNotificationFormatter.updatesTitle(names.size))
            .setContentText(body)
            .setStyle(NotificationCompat.BigTextStyle().bigText(body))
            .setContentIntent(openAppIntent(context, DESTINATION_UPDATES))
            .setAutoCancel(true)
            .setCategory(NotificationCompat.CATEGORY_RECOMMENDATION)
            .build()
        return try {
            NotificationManagerCompat.from(context).notify(ID_UPDATES_AVAILABLE, notification)
            true
        } catch (e: SecurityException) {
            Log.w(TAG, "notification permission missing", e)
            false
        } catch (e: Exception) {
            Log.w(TAG, "could not post update notification", e)
            false
        }
    }
}
