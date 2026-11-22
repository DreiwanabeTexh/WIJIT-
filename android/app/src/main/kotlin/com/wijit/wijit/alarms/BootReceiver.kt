package com.wijit.wijit.alarms

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import com.wijit.wijit.background.BackgroundPrefs
import com.wijit.wijit.background.OjoService

/**
 * After a reboot: schedule future alarms again, ring ones missed by up to 30 minutes at once, drop older
 * ones (spec 012), and restart background mode only if the user had it on.
 */
class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Intent.ACTION_BOOT_COMPLETED) return
        val scheduling = AlarmScheduling(context)
        val plan = AlarmBootPlan.plan(scheduling.store.all(), System.currentTimeMillis())

        plan.rearm.forEach { scheduling.rearm(it) }
        plan.dropped.forEach { scheduling.store.remove(it.id) }
        plan.fireNow.forEach { missed ->
            scheduling.takeDue(missed.id)?.let { AlarmRingService.ring(context, it) }
        }

        if (BackgroundPrefs.isOn(context)) {
            runCatching { OjoService.start(context) }
        }
    }
}
