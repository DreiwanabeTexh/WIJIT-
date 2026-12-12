import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/domain/ojo_stage.dart';
import 'package:wijit/platform/nudge_settings.dart';

void main() {
  final day = DateTime(2026, 12, 9, 14);

  Map<String, int> tally(
    StagePicker p,
    int n, {
    required bool chat,
    bool needsTap = false,
  }) {
    final m = <String, int>{};
    for (var i = 0; i < n; i++) {
      // Spread over days so the trip cooldown never applies.
      final s = p.pick(
        chat: chat,
        needsTap: needsTap,
        mode: SpotsMode.mix,
        now: day.add(Duration(days: i)),
      );
      m[s] = (m[s] ?? 0) + 1;
    }
    return m;
  }

  test('corner-only mode is always corner', () {
    final p = StagePicker(Random(1));
    for (final chat in [true, false]) {
      for (var i = 0; i < 100; i++) {
        expect(p.pick(chat: chat, mode: SpotsMode.corner, now: day), 'corner');
      }
    }
  });

  test('calm reminders are always corner', () {
    final p = StagePicker(Random(2));
    for (var i = 0; i < 100; i++) {
      expect(
        p.pick(chat: false, calm: true, mode: SpotsMode.mix, now: day),
        'corner',
      );
    }
  });

  test('reminders: weights 35/20/15/15/15, never a walk-by', () {
    final m = tally(StagePicker(Random(3)), 4000, chat: false);
    expect(m.keys.toSet(), {'corner', 'edge', 'top', 'bottom', 'sneak'});
    expect(m['corner']! / 4000, closeTo(0.35, 0.03));
    expect(m['edge']! / 4000, closeTo(0.20, 0.03));
    expect(m['sneak']! / 4000, closeTo(0.15, 0.03));
  });

  test('chats that need a tap never walk, run or trip', () {
    final m = tally(StagePicker(Random(4)), 4000, chat: true, needsTap: true);
    expect(m.keys.toSet(), {'corner', 'edge', 'top', 'bottom', 'sneak'});
    expect(m['corner']! / 4000, closeTo(0.25, 0.03));
    expect(m['edge']! / 4000, closeTo(0.25, 0.03));
  });

  test('other chats: walk 38, run 12, trip 5, corner 10', () {
    final m = tally(StagePicker(Random(5)), 6000, chat: true);
    expect(m['walk']! / 6000, closeTo(0.38, 0.03));
    expect(m['run']! / 6000, closeTo(0.12, 0.025));
    expect(m['trip']! / 6000, closeTo(0.05, 0.02));
    expect(m['corner']! / 6000, closeTo(0.10, 0.03));
  });

  test('no two trips within 2 hours', () {
    final p = StagePicker(Random(6));
    var t = day;
    final trips = <DateTime>[];
    for (var i = 0; i < 3000; i++) {
      t = t.add(const Duration(minutes: 1));
      if (p.pick(chat: true, mode: SpotsMode.mix, now: t) == 'trip') {
        trips.add(t);
      }
    }
    expect(trips, isNotEmpty);
    for (var i = 1; i < trips.length; i++) {
      expect(
        trips[i].difference(trips[i - 1]) >= const Duration(hours: 2),
        isTrue,
      );
    }
  });

  test('a blocked trip becomes walk', () {
    // Every draw lands at 52 of 100: the trip slot (walk 0-37, run 38-49, trip 50-54).
    final p = StagePicker(_Fixed(52));
    expect(p.pick(chat: true, mode: SpotsMode.mix, now: day), 'trip');
    final soon = day.add(const Duration(hours: 1));
    expect(p.pick(chat: true, mode: SpotsMode.mix, now: soon), 'walk');
    final later = day.add(const Duration(hours: 2));
    expect(p.pick(chat: true, mode: SpotsMode.mix, now: later), 'trip');
  });
}

class _Fixed implements Random {
  _Fixed(this.v);
  final int v;
  @override
  int nextInt(int max) => v;
  @override
  bool nextBool() => false;
  @override
  double nextDouble() => 0;
}
