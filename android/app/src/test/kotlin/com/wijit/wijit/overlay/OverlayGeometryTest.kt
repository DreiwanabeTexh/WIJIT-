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
    // Spec 015: OJO's stages. Each has its own window; only the walk-bys let taps through.
    private fun layout(stage: String?, side: String? = "bottomLeft") =
        OverlayGeometry.layoutFor(stage, side, density = 3f, displayWidthPx = 1080)

    @Test
    fun noStageOrAnUnknownOneIsTodaysCornerWindow() {
        for (stage in listOf(null, "corner", "sneak", "dance")) {
            val l = layout(stage)
            assertEquals(stage.toString(), OverlayGeometry.Layout(816, 612, OverlayGeometry.V.BOTTOM, OverlayGeometry.H.START, 0, true), l)
        }
        assertEquals(OverlayGeometry.H.END, layout("corner", "bottomRight").h)
    }

    @Test
    fun spotsSitOnTheirEdgeAndTakeTaps() {
        val edge = layout("edge", "bottomRight")
        assertEquals(OverlayGeometry.V.CENTER, edge.v)
        assertEquals(OverlayGeometry.H.END, edge.h)
        assertEquals(OverlayGeometry.EDGE_W_DP * 3, edge.widthPx)
        assertEquals(OverlayGeometry.EDGE_H_DP * 3, edge.heightPx)
        assertTrue(edge.yPx < 0) // a little above the middle
        assertTrue(edge.touchable)

        val top = layout("top")
        assertEquals(OverlayGeometry.V.TOP, top.v)
        assertEquals(OverlayGeometry.H.START, top.h)
        assertEquals(OverlayGeometry.TOP_H_DP * 3, top.heightPx)
        assertTrue(top.touchable)

        val bottom = layout("bottom", "bottomRight")
        assertEquals(OverlayGeometry.V.BOTTOM, bottom.v)
        assertEquals(OverlayGeometry.H.CENTER, bottom.h)
        assertTrue(bottom.touchable)
    }

    @Test
    fun walkBysSpanTheBottomAndLetEveryTapThrough() {
        for (stage in listOf("walk", "run", "trip")) {
            val l = layout(stage)
            assertEquals(1080, l.widthPx)
            assertEquals(OverlayGeometry.STRIP_H_DP * 3, l.heightPx)
            assertEquals(OverlayGeometry.V.BOTTOM, l.v)
            assertEquals(false, l.touchable)
        }
    }

    @Test
    fun touchableWindowsStaySmall() {
        for (stage in listOf("corner", "edge", "top", "bottom")) {
            val l = layout(stage)
            assertTrue(stage, l.widthPx <= 290 * 3 && l.heightPx <= 250 * 3)
        }
    }
}
