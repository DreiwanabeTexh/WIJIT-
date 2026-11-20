import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/domain/clock.dart';

void main() {
  group('FakeClock', () {
    test('returns the time it was created with', () {
      final t = DateTime(2026, 11, 20, 9);
      expect(FakeClock(t).now(), t);
    });

    test('advance moves time forward without sleeping', () {
      final clock = FakeClock(DateTime(2026, 11, 20, 9));
      clock.advance(const Duration(seconds: 10));
      expect(clock.now(), DateTime(2026, 11, 20, 9, 0, 10));
    });
  });
}
