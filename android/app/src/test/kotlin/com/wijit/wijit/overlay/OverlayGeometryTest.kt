package com.wijit.wijit.overlay

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class OverlayGeometryTest {
    @Test
    fun theWindowJustFitsOjoAndTheBubble() {
        // 3x density phone, 1080 px wide (360 dp): the full composition fits.
        val size = OverlayGeometry.windowSize(density = 3f, displayWidthPx = 1080)
        assertEquals(OverlayGeometry.WIDTH_DP * 3, size.widthPx)
        assertEquals(OverlayGeometry.HEIGHT_DP * 3, size.heightPx)
    }

    @Test
    fun theWindowStaysSmallBecauseItsTransparentAreaTakesTouches() {
        assertTrue(OverlayGeometry.WIDTH_DP in 260..290)
        assertTrue(OverlayGeometry.HEIGHT_DP in 200..230)
    }

    @Test
    fun aNarrowScreenNeverGetsAWiderWindowThanItself() {
        val size = OverlayGeometry.windowSize(density = 2f, displayWidthPx = 480) // 240 dp
        assertEquals(480, size.widthPx)
        assertEquals(OverlayGeometry.HEIGHT_DP * 2, size.heightPx)
    }
}
