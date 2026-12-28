package net.xzos.upgradeall

import android.content.Intent

/**
 * Remembers which top-level destination a notification tap asked for until
 * Flutter consumes it through `backgroundCheck.consumeLaunchDestination`.
 */
object LaunchDestination {
    private var pending: String? = null

    @Synchronized
    fun record(intent: Intent?) {
        val destination = intent?.getStringExtra(UpdateNotifications.EXTRA_OPEN_DESTINATION) ?: return
        if (destination == UpdateNotifications.DESTINATION_UPDATES ||
            destination == UpdateNotifications.DESTINATION_TASKS
        ) {
            pending = destination
        }
        intent.removeExtra(UpdateNotifications.EXTRA_OPEN_DESTINATION)
    }

    @Synchronized
    fun consume(): String? {
        val value = pending
        pending = null
        return value
    }
}
