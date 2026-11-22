package com.wijit.wijit.alarms

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/** Fires when an alarm's time arrives (also with the app closed). Hands over to the ringing service. */
class AlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val id = intent.getIntExtra(AlarmScheduling.EXTRA_ID, -1)
        if (id < 0) return
        val alarm = AlarmScheduling(context).takeDue(id) ?: return // cancelled in the meantime
        AlarmRingService.ring(context, alarm)
    }
}
