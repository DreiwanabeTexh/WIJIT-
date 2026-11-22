package com.wijit.wijit.alarms

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

private class MemoryPersistence : AlarmPersistence {
    var text: String? = null
    override fun read(): String? = text
    override fun write(text: String) { this.text = text }
}

class AlarmStoreTest {
    private val vitamin = StoredAlarm(7, 1_000_000L, "Vitamin C", "After breakfast", "medication")
    private val wake = StoredAlarm(1, 500_000L, "Wake up", "", "alarm")

    @Test
    fun codecRoundTripsAwkwardText() {
        val tricky = StoredAlarm(3, 42L, "Gamot, 8:00|AM\nline", "Ang \"bitamina\" ñ é 😀 100%", "medication")
        assertEquals(listOf(tricky, wake), AlarmCodec.decode(AlarmCodec.encode(listOf(tricky, wake))))
    }

    @Test
    fun decodeSkipsMalformedLinesAndHandlesEmpty() {
        assertTrue(AlarmCodec.decode(null).isEmpty())
        assertTrue(AlarmCodec.decode("").isEmpty())
        val text = AlarmCodec.encode(listOf(wake)) + "\nthis is garbage\n,,,\nx,y,z,a,b"
        assertEquals(listOf(wake), AlarmCodec.decode(text))
    }

    @Test
    fun storeKeepsAlarmsSortedByTimeAndPersists() {
        val persistence = MemoryPersistence()
        val store = AlarmStore(persistence)
        store.put(vitamin)
        store.put(wake)
        assertEquals(listOf(wake, vitamin), store.all())
        // a second store over the same storage sees the same alarms (like after a restart)
        assertEquals(listOf(wake, vitamin), AlarmStore(persistence).all())
    }

    @Test
    fun puttingTheSameIdReplacesIt() {
        val store = AlarmStore(MemoryPersistence())
        store.put(vitamin)
        store.put(vitamin.copy(atMillis = 2_000_000L, title = "Vitamin C (late)"))
        assertEquals(1, store.all().size)
        assertEquals("Vitamin C (late)", store.all().single().title)
    }

    @Test
    fun removeReturnsTheAlarmOrNull() {
        val store = AlarmStore(MemoryPersistence())
        store.put(vitamin)
        assertEquals(vitamin, store.remove(7))
        assertNull(store.remove(7))
        assertTrue(store.all().isEmpty())
    }

    @Test
    fun bootPlanRearmsFutureAlarmsRingsRecentlyMissedOnesAndDropsOldOnes() {
        val now = 10_000_000L
        val grace = AlarmTiming.MISSED_GRACE_MS
        val future = wake.copy(id = 1, atMillis = now + 60_000)
        val justNow = wake.copy(id = 2, atMillis = now)
        val missedTenMinutes = wake.copy(id = 3, atMillis = now - 10 * 60_000)
        val atTheLimit = wake.copy(id = 4, atMillis = now - grace)
        val tooOld = wake.copy(id = 5, atMillis = now - grace - 1)
        val plan = AlarmBootPlan.plan(listOf(future, justNow, missedTenMinutes, atTheLimit, tooOld), now)
        assertEquals(listOf(future), plan.rearm)
        assertEquals(listOf(2, 3, 4), plan.fireNow.map { it.id })
        assertEquals(listOf(5), plan.dropped.map { it.id })
    }

    @Test
    fun timingConstantsMatchTheSpec() {
        assertEquals(5 * 60_000L, AlarmTiming.SNOOZE_MS)
        assertEquals(2 * 60_000L, AlarmTiming.AUTO_STOP_MS)
        assertEquals(30 * 60_000L, AlarmTiming.MISSED_GRACE_MS)
    }
}
