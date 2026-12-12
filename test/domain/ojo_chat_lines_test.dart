import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/domain/ojo_chat_lines.dart';

/// Spec 014 AC7: every chat line fits the bubble (D36's 40-character cap).
const cap = 40;

const pools = {
  'wellbeing': wellbeingLines,
  'motivation': motivationLines,
  'joke': jokeLines,
  'oneLiner': oneLinerLines,
  'movie': movieLines,
  'christmas': christmasLines,
};

const factPools = {
  'screenStreak': screenStreakLines,
  'screenToday': screenTodayLines,
};

void main() {
  test('named lines with a 12-letter name are at most $cap runes', () {
    for (final template in namedLines) {
      expect(template, contains('{name}'));
      final text = template.replaceAll('{name}', 'Maximiliano1');
      expect(text.runes.length, lessThanOrEqualTo(cap), reason: text);
    }
  });

  group('every line fits the bubble (AC7)', () {
    pools.forEach((name, pool) {
      test('$name lines and punchlines are at most $cap runes', () {
        for (final line in pool) {
          expect(
            line.text.runes.length,
            lessThanOrEqualTo(cap),
            reason: line.text,
          );
          final punchline = line.punchline;
          if (punchline != null) {
            expect(
              punchline.runes.length,
              lessThanOrEqualTo(cap),
              reason: punchline,
            );
          }
        }
      });
    });

    factPools.forEach((name, pool) {
      test('$name facts with "$longestDuration" are at most $cap runes', () {
        for (final template in pool) {
          expect(template, contains('{t}'));
          final text = template.replaceAll('{t}', longestDuration);
          expect(text.runes.length, lessThanOrEqualTo(cap), reason: text);
        }
      });
    });
  });

  test('every pool has lines', () {
    for (final pool in [...pools.values, ...factPools.values]) {
      expect(pool, isNotEmpty);
    }
  });

  test('jokes all have punchlines; other chats have none', () {
    expect(jokeLines.every((l) => l.punchline != null), isTrue);
    for (final pool in [
      wellbeingLines,
      motivationLines,
      oneLinerLines,
      movieLines,
    ]) {
      expect(pool.every((l) => l.punchline == null), isTrue);
    }
  });
}
