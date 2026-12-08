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
    const val HEIGHT_DP = 220

    data class Size(val widthPx: Int, val heightPx: Int)

    fun windowSize(density: Float, displayWidthPx: Int): Size =
        Size(
            widthPx = minOf((WIDTH_DP * density).toInt(), displayWidthPx),
            heightPx = (HEIGHT_DP * density).toInt(),
        )
}
