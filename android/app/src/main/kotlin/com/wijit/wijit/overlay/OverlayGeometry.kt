package com.wijit.wijit.overlay

/**
 * Size of the overlay window. It is anchored flush to a bottom screen corner and just holds OJO
 * (peeking, cropped by the screen edges) and his bubble above him: the same composition as the
 * Settings preview, see `PeekComposition` in lib/ui/widgets/peek_composition.dart (keep the two
 * numbers in sync). The transparent part of the window still takes touches, so it is kept small.
 * Pure Kotlin so it is unit tested.
 */
object OverlayGeometry {
    const val WIDTH_DP = 272
    const val HEIGHT_DP = 204

    data class Size(val widthPx: Int, val heightPx: Int)

    fun windowSize(density: Float, displayWidthPx: Int): Size =
        Size(
            widthPx = minOf((WIDTH_DP * density).toInt(), displayWidthPx),
            heightPx = (HEIGHT_DP * density).toInt(),
        )
    // Spec 015: OJO's stages. Keep in sync with `StageGeometry` in lib/overlay/stage_geometry.dart.
    const val EDGE_W_DP = 240
    const val EDGE_H_DP = 236
    const val EDGE_Y_DP = -60
    const val TOP_H_DP = 232
    const val STRIP_H_DP = 236

    enum class V { TOP, CENTER, BOTTOM }
    enum class H { START, CENTER, END }

    data class Layout(val widthPx: Int, val heightPx: Int, val v: V, val h: H, val yPx: Int, val touchable: Boolean)

    /**
     * Where the window goes for a peek [stage] (`corner`, `edge`, `top`, `bottom`, `walk`, `run`, `trip`;
     * anything else, including `sneak`'s first spot, is today's corner) on the [side] of the `corner`
     * field. Only the walk-bys span the screen, so they let every tap through to the app underneath.
     */
    fun layoutFor(stage: String?, side: String?, density: Float, displayWidthPx: Int): Layout {
        val h = if (side == "bottomRight") H.END else H.START
        fun dp(v: Int) = (v * density).toInt()
        val corner = windowSize(density, displayWidthPx)
        return when (stage) {
            "edge" -> Layout(minOf(dp(EDGE_W_DP), displayWidthPx), dp(EDGE_H_DP), V.CENTER, h, dp(EDGE_Y_DP), true)
            "top" -> Layout(corner.widthPx, dp(TOP_H_DP), V.TOP, h, 0, true)
            "bottom" -> Layout(corner.widthPx, corner.heightPx, V.BOTTOM, H.CENTER, 0, true)
            "walk", "run", "trip" -> Layout(displayWidthPx, dp(STRIP_H_DP), V.BOTTOM, H.CENTER, 0, false)
            else -> Layout(corner.widthPx, corner.heightPx, V.BOTTOM, h, 0, true)
        }
    }
}
