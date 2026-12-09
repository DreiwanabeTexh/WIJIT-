package com.wijit.wijit.contextgate

/**
 * When the current unbroken phone use began (Dev 2's D6), worked out from Android's usage events.
 * Pure logic so it is unit-tested without a device. Reports a fact only: the screen-time rule
 * (how many minutes is too many) lives in Dart.
 */
object ScreenSession {
    // UsageEvents.Event constants (API 28+), copied so tests need no Android SDK.
    const val SCREEN_INTERACTIVE = 15
    const val SCREEN_NON_INTERACTIVE = 16
    const val KEYGUARD_SHOWN = 17
    const val KEYGUARD_HIDDEN = 18

    /**
     * [events] are (type, time in ms) in time order. Returns when the user last unlocked the phone
     * (or turned the screen on, for a phone without a lock screen) since the screen was last off;
     * null when the screen is off now, the lock screen is showing, or nothing is known.
     */
    fun since(events: List<Pair<Int, Long>>, interactiveNow: Boolean): Long? {
        if (!interactiveNow) return null
        var screenOnAt: Long? = null
        var unlockedAt: Long? = null
        var locked = false
        for ((type, time) in events) {
            when (type) {
                SCREEN_INTERACTIVE -> screenOnAt = time
                SCREEN_NON_INTERACTIVE -> {
                    screenOnAt = null
                    unlockedAt = null
                }
                KEYGUARD_SHOWN -> {
                    locked = true
                    unlockedAt = null
                }
                KEYGUARD_HIDDEN -> {
                    locked = false
                    unlockedAt = time
                }
            }
        }
        if (locked) return null
        return unlockedAt ?: screenOnAt
    }
    /**
     * How long the phone was in use (unlocked, or screen on without a lock screen) between
     * [startOfDay] and [now], in ms, for OJO's screen-time facts (spec 014). [events] are (type,
     * time in ms) in time order, queried from [startOfDay]. If the day's first event ends a use,
     * the phone was already in use at [startOfDay]; with no events, it was if the screen is on now.
     */
    fun todayTotal(events: List<Pair<Int, Long>>, startOfDay: Long, now: Long, interactiveNow: Boolean): Long {
        val today = events.filter { it.second in startOfDay..now }
        var start: Long? = when (today.firstOrNull()?.first) {
            null -> if (interactiveNow) startOfDay else null
            SCREEN_NON_INTERACTIVE, KEYGUARD_SHOWN -> startOfDay
            else -> null
        }
        // A start from screen-on alone is only use if no lock screen follows it.
        var unlocked = start != null
        var total = 0L
        for ((type, time) in today) {
            when (type) {
                SCREEN_INTERACTIVE -> {
                    start = time
                    unlocked = false
                }
                KEYGUARD_HIDDEN -> {
                    start = time
                    unlocked = true
                }
                KEYGUARD_SHOWN -> {
                    if (unlocked) start?.let { total += time - it }
                    start = null
                }
                SCREEN_NON_INTERACTIVE -> {
                    start?.let { total += time - it }
                    start = null
                }
            }
        }
        if (interactiveNow) start?.let { total += now - it }
        return total
    }
}
