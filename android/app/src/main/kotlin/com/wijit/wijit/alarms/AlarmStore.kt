package com.wijit.wijit.alarms

import java.net.URLDecoder
import java.net.URLEncoder

/** Timing rules of spec 012. */
object AlarmTiming {
    const val SNOOZE_MS = 5 * 60_000L
    const val AUTO_STOP_MS = 2 * 60_000L

    /** After a reboot, an alarm missed by at most this long rings at once; older ones are dropped. */
    const val MISSED_GRACE_MS = 30 * 60_000L
}

/** An alarm kept on the device so it can be rescheduled without the app running. */
data class StoredAlarm(
    val id: Int,
    val atMillis: Long,
    val title: String,
    val message: String,
    /** "alarm" or "medication". */
    val kind: String,
)

/** Where the encoded alarms live (SharedPreferences in the app, memory in tests). */
interface AlarmPersistence {
    fun read(): String?
    fun write(text: String)
}

/**
 * One alarm per line: id,atMillis,kind,title,message with title and message URL-encoded (so commas,
 * newlines, quotes and any language survive). No JSON library, so it is plain-JVM testable.
 */
object AlarmCodec {
    fun encode(alarms: List<StoredAlarm>): String =
        alarms.joinToString("\n") { a ->
            listOf(a.id, a.atMillis, a.kind, enc(a.title), enc(a.message)).joinToString(",")
        }

    fun decode(text: String?): List<StoredAlarm> =
        text.orEmpty().lines().mapNotNull { line ->
            val p = line.split(",")
            if (p.size != 5) return@mapNotNull null
            val id = p[0].toIntOrNull() ?: return@mapNotNull null
            val at = p[1].toLongOrNull() ?: return@mapNotNull null
            if (p[2].isEmpty()) return@mapNotNull null
            runCatching {
                StoredAlarm(id = id, atMillis = at, title = dec(p[3]), message = dec(p[4]), kind = p[2])
            }.getOrNull()
        }

    private fun enc(s: String) = URLEncoder.encode(s, "UTF-8")
    private fun dec(s: String) = URLDecoder.decode(s, "UTF-8")
}

class AlarmStore(private val persistence: AlarmPersistence) {
    /** Soonest first. */
    fun all(): List<StoredAlarm> = AlarmCodec.decode(persistence.read()).sortedBy { it.atMillis }

    /** Replaces an alarm with the same id. */
    fun put(alarm: StoredAlarm) {
        save(all().filter { it.id != alarm.id } + alarm)
    }

    fun remove(id: Int): StoredAlarm? {
        val current = all()
        val found = current.firstOrNull { it.id == id } ?: return null
        save(current.filter { it.id != id })
        return found
    }

    private fun save(alarms: List<StoredAlarm>) = persistence.write(AlarmCodec.encode(alarms))
}

/** What to do with stored alarms when the phone has just booted. */
object AlarmBootPlan {
    data class Plan(
        val rearm: List<StoredAlarm>,
        val fireNow: List<StoredAlarm>,
        val dropped: List<StoredAlarm>,
    )

    fun plan(alarms: List<StoredAlarm>, nowMs: Long, graceMs: Long = AlarmTiming.MISSED_GRACE_MS): Plan {
        val rearm = alarms.filter { it.atMillis > nowMs }
        val past = alarms.filter { it.atMillis <= nowMs }
        return Plan(
            rearm = rearm,
            fireNow = past.filter { nowMs - it.atMillis <= graceMs },
            dropped = past.filter { nowMs - it.atMillis > graceMs },
        )
    }
}
