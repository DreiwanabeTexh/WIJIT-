package com.wijit.wijit.overlay

/** Schedules work later. The real one wraps Android's Handler; tests use a fake clock. */
interface Scheduler {
    fun postDelayed(delayMs: Long, task: () -> Unit): Cancelable
}

interface Cancelable {
    fun cancel()
}

/** Whatever actually puts the bubble on screen (window + engine). Pure interface so timing is unit tested. */
interface OverlaySurface {
    fun attach()
    fun detach()
}

/** Why a bubble ended by itself. Hiding on request sends no reason. */
enum class EndReason { ACTION_TAPPED, RETRACTED }

/**
 * The timing rules of one bubble (spec 005 FR-003, 005, 007, 008; constitution V):
 * - it retracts by itself after a time that is always inside 8-12 s (default 10 s, never longer than 12 s);
 * - tapping the action, the timer, or hide ends it, and exactly one of them wins;
 * - hiding on request sends no event;
 * - a second show replaces the first and restarts the timer.
 * Pure Kotlin: no Android classes.
 */
class OverlayLifecycle(
    private val scheduler: Scheduler,
    private val surface: OverlaySurface,
    private val onEnded: (EndReason) -> Unit,
    requestedRetractMs: Long = DEFAULT_RETRACT_MS,
) {
    val retractMs: Long = requestedRetractMs.coerceIn(MIN_RETRACT_MS, MAX_RETRACT_MS)

    var isShowing = false
        private set

    private var timer: Cancelable? = null

    fun show() {
        if (isShowing) {
            timer?.cancel()
            surface.detach()
        }
        surface.attach()
        isShowing = true
        timer = scheduler.postDelayed(retractMs) { end(EndReason.RETRACTED) }
    }

    fun actionTapped() {
        if (isShowing) end(EndReason.ACTION_TAPPED)
    }

    /** Removes the bubble without telling anyone. */
    fun hide() {
        if (!isShowing) return
        timer?.cancel()
        timer = null
        isShowing = false
        surface.detach()
    }

    private fun end(reason: EndReason) {
        if (!isShowing) return
        hide()
        onEnded(reason)
    }

    companion object {
        const val MIN_RETRACT_MS = 8_000L
        const val MAX_RETRACT_MS = 12_000L
        const val DEFAULT_RETRACT_MS = 10_000L
    }
}
