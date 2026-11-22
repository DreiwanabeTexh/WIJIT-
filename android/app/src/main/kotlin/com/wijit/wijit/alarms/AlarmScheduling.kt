package com.wijit.wijit.alarms

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Handler
import android.os.Looper
import com.wijit.wijit.MainActivity
import java.util.concurrent.CopyOnWriteArrayList

/** SharedPreferences-backed storage for [AlarmStore]. `commit` (not `apply`) so a save survives an immediate kill. */
class PrefsAlarmPersistence(context: Context) : AlarmPersistence {
    private val prefs = context.applicationContext.getSharedPreferences("wijit_alarms", Context.MODE_PRIVATE)

    override fun read(): String? = prefs.getString("alarms", null)

    override fun write(text: String) {
        prefs.edit().putString("alarms", text).commit()
    }
}

/**
 * Schedules alarms with `AlarmManager.setAlarmClock`: exact, wakes the device, exempt from Doze, and
 * needs no special permission (Android shows its alarm icon while one is pending). Kotlin only rings
 * and reports; which alarms exist is decided in Dart (spec 012).
 */
class AlarmScheduling(context: Context) {
    private val ctx = context.applicationContext
    private val manager = ctx.getSystemService(Context.ALARM_SERVICE) as AlarmManager
    val store = AlarmStore(PrefsAlarmPersistence(ctx))

    /** Arms first, stores second: if Android refuses (for example no exact-alarm permission) nothing is saved. */
    fun schedule(alarm: StoredAlarm) {
        arm(alarm)
        store.put(alarm)
    }

    fun cancel(id: Int) {
        store.remove(id)
        manager.cancel(firePendingIntent(id))
    }

    /** The alarm is going off: take it out of the store (one-shot) and return it, or null if it was cancelled. */
    fun takeDue(id: Int): StoredAlarm? = store.remove(id)

    /** Arm an alarm that is already in the store (used after a reboot). */
    fun rearm(alarm: StoredAlarm) = arm(alarm)

    private fun arm(alarm: StoredAlarm) {
        val show = PendingIntent.getActivity(
            ctx, 0, Intent(ctx, MainActivity::class.java),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        manager.setAlarmClock(AlarmManager.AlarmClockInfo(alarm.atMillis, show), firePendingIntent(alarm.id))
    }

    private fun firePendingIntent(id: Int): PendingIntent {
        val intent = Intent(ctx, AlarmReceiver::class.java)
            .setAction(ACTION_FIRE)
            .setData(Uri.parse("wijit-alarm://$id"))
            .putExtra(EXTRA_ID, id)
        return PendingIntent.getBroadcast(ctx, id, intent, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
    }

    companion object {
        const val ACTION_FIRE = "com.wijit.wijit.ALARM_FIRE"
        const val EXTRA_ID = "id"
    }
}

/** Tells every registered Dart side (screen and background service) what happened to an alarm. */
object AlarmEvents {
    private val listeners = CopyOnWriteArrayList<(Int, String) -> Unit>()
    private val main = Handler(Looper.getMainLooper())

    fun add(listener: (Int, String) -> Unit) = listeners.add(listener)

    fun remove(listener: (Int, String) -> Unit) = listeners.remove(listener)

    /** [type] is "rang", "stopped" or "snoozed". */
    fun emit(id: Int, type: String) {
        main.post { listeners.forEach { it(id, type) } }
    }
}
