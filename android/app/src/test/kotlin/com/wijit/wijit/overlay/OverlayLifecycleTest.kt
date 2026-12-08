package com.wijit.wijit.overlay

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

/** Fake clock + scheduler so retract timing is tested without waiting. */
private class FakeScheduler : Scheduler {
    private class Task(val at: Long, val run: () -> Unit) : Cancelable {
        var cancelled = false
        var done = false
        override fun cancel() { cancelled = true }
    }

    private var now = 0L
    private val tasks = mutableListOf<Task>()

    override fun postDelayed(delayMs: Long, task: () -> Unit): Cancelable {
        val t = Task(now + delayMs, task)
        tasks += t
        return t
    }

    fun advance(ms: Long) {
        now += ms
        tasks.filter { !it.cancelled && !it.done && it.at <= now }.forEach {
            it.done = true
            it.run()
        }
    }
}

private class FakeSurface : OverlaySurface {
    var attached = 0
    var detached = 0
    val visible get() = attached - detached
    override fun attach() { attached++ }
    override fun detach() { detached++ }
}

class OverlayLifecycleTest {
    private val scheduler = FakeScheduler()
    private val surface = FakeSurface()
    private val ended = mutableListOf<EndReason>()

    private fun lifecycle(requestedMs: Long = OverlayLifecycle.DEFAULT_RETRACT_MS) =
        OverlayLifecycle(scheduler, surface, { ended += it }, requestedMs)

    @Test
    fun defaultRetractIsInsideTheEightToTwelveSecondWindow() {
        assertTrue(OverlayLifecycle.DEFAULT_RETRACT_MS in 8_000L..12_000L)
        assertEquals(8_000L, OverlayLifecycle.MIN_RETRACT_MS)
        assertEquals(12_000L, OverlayLifecycle.MAX_RETRACT_MS)
    }

    @Test
    fun requestedRetractIsClampedIntoTheWindow() {
        assertEquals(8_000L, lifecycle(1_000).retractMs)
        assertEquals(12_000L, lifecycle(60_000).retractMs)
        assertEquals(9_500L, lifecycle(9_500).retractMs)
    }

    @Test
    fun showAttachesAndAnUntouchedBubbleRetractsOnTime() {
        val l = lifecycle()
        l.show()
        assertTrue(l.isShowing)
        assertEquals(1, surface.visible)

        scheduler.advance(l.retractMs - 1)
        assertTrue("still showing just before the deadline", l.isShowing)

        scheduler.advance(1)
        assertFalse(l.isShowing)
        assertEquals(0, surface.visible)
        assertEquals(listOf(EndReason.RETRACTED), ended)
    }

    @Test
    fun neverStaysLongerThanTwelveSeconds() {
        val l = lifecycle(requestedMs = Long.MAX_VALUE)
        l.show()
        scheduler.advance(12_000)
        assertFalse(l.isShowing)
        assertEquals(listOf(EndReason.RETRACTED), ended)
    }

    @Test
    fun tappingTheActionEndsItAtOnceWithOneEventAndCancelsTheTimer() {
        val l = lifecycle()
        l.show()
        scheduler.advance(2_000)
        l.actionTapped()
        assertFalse(l.isShowing)
        assertEquals(listOf(EndReason.ACTION_TAPPED), ended)

        scheduler.advance(60_000)
        assertEquals("the cancelled timer must not fire a second event", 1, ended.size)
        assertEquals(0, surface.visible)
    }

    @Test
    fun hidingOnRequestRemovesItAndSendsNoEvent() {
        val l = lifecycle()
        l.show()
        l.hide()
        assertFalse(l.isShowing)
        assertEquals(0, surface.visible)
        scheduler.advance(60_000)
        assertTrue(ended.isEmpty())
    }

    @Test
    fun hideWhenNothingIsShowingDoesNothing() {
        val l = lifecycle()
        l.hide()
        l.actionTapped()
        assertEquals(0, surface.attached)
        assertEquals(0, surface.detached)
        assertTrue(ended.isEmpty())
    }

    @Test
    fun aSecondShowReplacesTheFirstAndRestartsTheTimer() {
        val l = lifecycle()
        l.show()
        scheduler.advance(6_000)
        l.show()
        assertEquals("only one bubble on screen", 1, surface.visible)

        scheduler.advance(6_000) // 12 s after the first show, 6 s after the second
        assertTrue("timer restarted, so still showing", l.isShowing)

        scheduler.advance(l.retractMs - 6_000)
        assertFalse(l.isShowing)
        assertEquals(listOf(EndReason.RETRACTED), ended)
    }

    @Test
    fun eachShowUsesTheRetractTimeAskedForThatBubble() {
        val l = lifecycle()
        l.show(requestedRetractMs = 9_000)
        assertEquals(9_000L, l.retractMs)
        scheduler.advance(8_999)
        assertTrue(l.isShowing)
        scheduler.advance(1)
        assertFalse(l.isShowing)
        assertEquals(listOf(EndReason.RETRACTED), ended)

        l.show(requestedRetractMs = 12_000) // the next bubble: the slider moved
        scheduler.advance(11_999)
        assertTrue(l.isShowing)
        scheduler.advance(1)
        assertFalse(l.isShowing)
    }

    @Test
    fun anAskedRetractTimeIsClampedIntoTheWindow() {
        val l = lifecycle()
        l.show(requestedRetractMs = 500)
        assertEquals(8_000L, l.retractMs)
        l.show(requestedRetractMs = 600_000)
        assertEquals(12_000L, l.retractMs)
        scheduler.advance(12_000)
        assertFalse(l.isShowing)
    }

    @Test
    fun showWithoutAnAskedTimeUsesTheConstructorDefault() {
        val l = lifecycle(requestedMs = 11_000)
        l.show()
        assertEquals(11_000L, l.retractMs)
    }

    @Test
    fun theRetractTimeComesFromTheRequestInSeconds() {
        assertEquals(9_000L, OverlayLifecycle.retractMsFrom(mapOf("retractSeconds" to 9)))
        assertEquals(12_000L, OverlayLifecycle.retractMsFrom(mapOf("retractSeconds" to 12L)))
        assertEquals(11_000L, OverlayLifecycle.retractMsFrom(mapOf("retractSeconds" to 11.0)))
    }

    @Test
    fun aMissingOrOddRetractValueFallsBackToTheDefault() {
        val d = OverlayLifecycle.DEFAULT_RETRACT_MS
        assertEquals(d, OverlayLifecycle.retractMsFrom(emptyMap()))
        assertEquals(d, OverlayLifecycle.retractMsFrom(mapOf("retractSeconds" to null)))
        assertEquals(d, OverlayLifecycle.retractMsFrom(mapOf("retractSeconds" to "soon")))
    }

    @Test
    fun anOutOfRangeRetractValueInTheRequestIsClamped() {
        assertEquals(8_000L, OverlayLifecycle.retractMsFrom(mapOf("retractSeconds" to 1)))
        assertEquals(12_000L, OverlayLifecycle.retractMsFrom(mapOf("retractSeconds" to 600)))
        assertEquals(8_000L, OverlayLifecycle.retractMsFrom(mapOf("retractSeconds" to -3)))
        assertEquals(12_000L, OverlayLifecycle.retractMsFrom(mapOf("retractSeconds" to Long.MAX_VALUE)))
    }
}
