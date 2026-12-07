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
}
