import 'dart:math';

import '../platform/nudge_settings.dart';

/// Picks where OJO shows up (spec 015, "Who picks the stage"). The names are
/// the overlay request's `stage` values. Pure Dart; the Random is injected.
class StagePicker {
  StagePicker(this._random);

  final Random _random;
  DateTime? _lastTrip;

  static const _tripGap = Duration(hours: 2);

  // D43: the day test saw OJO mostly in the corner, so the other spots and
  // the walk-bys come up more often.
  static const _reminder = {
    'corner': 35,
    'edge': 20,
    'top': 15,
    'bottom': 15,
    'sneak': 15,
  };
  static const _needsTap = {
    'corner': 25,
    'edge': 25,
    'top': 15,
    'bottom': 15,
    'sneak': 20,
  };
  static const _chat = {
    'walk': 38,
    'run': 12,
    'trip': 5,
    'corner': 10,
    'edge': 12,
    'top': 8,
    'bottom': 8,
    'sneak': 7,
  };

  /// The stage for one bubble. [calm] is a retry, a welcome-back or night.
  /// [needsTap] is a chat the user must tap (a joke with a punchline).
  String pick({
    required bool chat,
    bool needsTap = false,
    bool calm = false,
    required SpotsMode mode,
    required DateTime now,
  }) {
    if (mode == SpotsMode.corner) return 'corner';
    if (!chat && calm) return 'corner';
    final weights = !chat ? _reminder : (needsTap ? _needsTap : _chat);
    var n = _random.nextInt(100);
    var stage = weights.keys.last;
    for (final e in weights.entries) {
      if (n < e.value) {
        stage = e.key;
        break;
      }
      n -= e.value;
    }
    if (stage == 'trip') {
      final last = _lastTrip;
      if (last != null && now.difference(last) < _tripGap) return 'walk';
      _lastTrip = now;
    }
    return stage;
  }
}
