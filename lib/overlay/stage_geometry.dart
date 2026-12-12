/// Where and how OJO shows up (spec 015), and the overlay window native makes
/// for each stage.
///
/// Native sizes and places the window (`OverlayGeometry.layoutFor` in
/// android/app/src/main/kotlin/com/wijit/wijit/overlay/OverlayGeometry.kt);
/// the Flutter side must fill exactly that window. Keep the numbers here in
/// sync with the Kotlin ones (a test reads both).
library;

import 'dart:math' as math;
import 'dart:ui';

/// The request's `stage`.
enum OjoStage {
  /// Today's peek from the bottom corner on the user's side.
  corner,

  /// Lies along the side edge, head and near arm around it.
  edge,

  /// Hangs upside down from the top edge.
  top,

  /// Pops up from the bottom centre like a gopher.
  bottom,

  /// Hide-and-seek between spots, then a corner peek.
  sneak,

  /// Waddles across the bottom of the screen, stops and talks.
  walk,

  /// Dashes across the bottom of the screen.
  run,

  /// Walks in, trips, gets up, talks and walks out.
  trip;

  /// The stage a request names; null or unknown is [corner] (old requests).
  static OjoStage fromName(String? name) =>
      values.asNameMap()[name] ?? OjoStage.corner;

  /// Crosses the full width; its window takes no taps, so no button.
  bool get walkBy => this == walk || this == run || this == trip;
}

abstract final class StageGeometry {
  /// `WIDTH_DP` x `HEIGHT_DP`: the corner (and sneak, bottom) window.
  static const corner = Size(272, 204);

  /// `EDGE_W_DP` x `EDGE_H_DP`, centred vertically and moved by
  /// [edgeOffsetY] (`EDGE_Y_DP`, up is negative), flush to the side.
  static const edge = Size(240, 236);
  static const edgeOffsetY = -60.0;

  /// `WIDTH_DP` x `TOP_H_DP`, under the status bar on the user's side.
  static const top = Size(272, 232);

  /// `STRIP_H_DP`: walk-bys span the display's width at the bottom.
  static const stripHeight = 236.0;

  /// The window for [stage] on a display [displayWidth] dp wide.
  static Size windowFor(OjoStage stage, double displayWidth) {
    final Size size = switch (stage) {
      OjoStage.edge => edge,
      OjoStage.top => top,
      OjoStage.walk ||
      OjoStage.run ||
      OjoStage.trip => Size(displayWidth, stripHeight),
      OjoStage.corner || OjoStage.bottom || OjoStage.sneak => corner,
    };
    return Size(math.min(size.width, displayWidth), size.height);
  }
}
