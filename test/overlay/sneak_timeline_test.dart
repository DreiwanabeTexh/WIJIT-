import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/overlay/sneak_timeline.dart';

Duration ms(int v) => Duration(milliseconds: v);

void main() {
  const plan = SneakTimeline();

  test('opposite corner, then the edge, then the peek at 3 s', () {
    expect(SneakTimeline.hideEnd, ms(3000));
    expect(plan.spotAt(Duration.zero), SneakSpot.opposite);
    expect(plan.spotAt(ms(1599)), SneakSpot.opposite);
    expect(plan.spotAt(ms(1600)), SneakSpot.edge);
    expect(plan.spotAt(ms(2999)), SneakSpot.edge);
    expect(plan.spotAt(ms(3000)), SneakSpot.peek);
  });

  test('peeks slowly for 1.2 s, ducks in 0.4 s; then 1.0 s and 0.4 s', () {
    expect(plan.riseAt(Duration.zero), 0);
    expect(plan.riseAt(ms(300)), inExclusiveRange(0, 1));
    expect(plan.riseAt(ms(1000)), 1);
    expect(plan.riseAt(ms(1400)), inExclusiveRange(0, 1));
    expect(plan.riseAt(ms(1600)), 0);
    expect(plan.riseAt(ms(1900)), inExclusiveRange(0, 1));
    expect(plan.riseAt(ms(2400)), 1);
    expect(plan.riseAt(ms(2800)), inExclusiveRange(0, 1));
    expect(plan.riseAt(ms(3000)), 0);
  });

  test('the first peek rises slower than the second', () {
    expect(plan.riseAt(ms(200)), lessThan(plan.riseAt(ms(1600 + 200))));
  });

  test('every rise is smooth', () {
    double? prev;
    for (var t = 0; t <= 3000; t += 4) {
      final r = plan.riseAt(ms(t));
      if (prev != null) expect((r - prev).abs(), lessThan(.05), reason: '$t');
      prev = r;
    }
  });

  test('a tap during the hide-and-seek jumps to the peek', () {
    final tapped = plan.peekAt(ms(800));
    expect(tapped.peekStart, ms(800));
    expect(tapped.spotAt(ms(800)), SneakSpot.peek);
    expect(tapped.spotAt(ms(700)), SneakSpot.opposite);
    // A late tap changes nothing.
    expect(plan.peekAt(ms(3200)).peekStart, ms(3000));
  });
}
