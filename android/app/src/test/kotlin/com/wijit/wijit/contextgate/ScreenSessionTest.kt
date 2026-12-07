package com.wijit.wijit.contextgate

import com.wijit.wijit.contextgate.ScreenSession.KEYGUARD_HIDDEN
import com.wijit.wijit.contextgate.ScreenSession.KEYGUARD_SHOWN
import com.wijit.wijit.contextgate.ScreenSession.SCREEN_INTERACTIVE
import com.wijit.wijit.contextgate.ScreenSession.SCREEN_NON_INTERACTIVE
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class ScreenSessionTest {
    private fun since(vararg events: Pair<Int, Long>, interactiveNow: Boolean = true) =
        ScreenSession.since(events.toList(), interactiveNow)

    @Test
    fun unlockStartsTheSession() {
        assertEquals(200L, since(SCREEN_INTERACTIVE to 100L, KEYGUARD_HIDDEN to 200L))
    }

    @Test
    fun screenOffEndsTheSessionAndTheNextUnlockStartsANewOne() {
        assertEquals(
            900L,
            since(
                SCREEN_INTERACTIVE to 100L, KEYGUARD_HIDDEN to 200L,
                SCREEN_NON_INTERACTIVE to 500L,
                SCREEN_INTERACTIVE to 800L, KEYGUARD_HIDDEN to 900L,
            ),
        )
    }

    @Test
    fun glancingAtTheLockScreenIsNotUse() {
        assertNull(
            since(
                SCREEN_INTERACTIVE to 100L, KEYGUARD_HIDDEN to 200L,
                SCREEN_NON_INTERACTIVE to 500L,
                SCREEN_INTERACTIVE to 800L, KEYGUARD_SHOWN to 801L,
            ),
        )
    }

    @Test
    fun aPhoneWithoutALockScreenCountsFromScreenOn() {
        assertEquals(800L, since(SCREEN_NON_INTERACTIVE to 500L, SCREEN_INTERACTIVE to 800L))
    }

    @Test
    fun screenOffRightNowIsUnknown() {
        assertNull(since(SCREEN_INTERACTIVE to 100L, KEYGUARD_HIDDEN to 200L, interactiveNow = false))
    }

    @Test
    fun noEventsInTheWindowIsUnknown() {
        assertNull(since())
    }

    @Test
    fun otherEventTypesAreIgnored() {
        assertEquals(200L, since(KEYGUARD_HIDDEN to 200L, 1 to 300L, 2 to 400L))
    }
}
