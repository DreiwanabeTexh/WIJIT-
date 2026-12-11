import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/platform/nudge_settings.dart';

void main() {
  group('nudgeSettingsFromJson', () {
    test('an empty or missing file gives the app defaults', () {
      final s = nudgeSettingsFromJson(const {});
      expect(s.gamingGate, isTrue);
      expect(s.suppressesGames, isTrue);
      expect(s.suppressesVideo, isTrue);
      expect(s.suppressesCalls, isTrue);
      expect(s.suppressesDnd, isTrue);
      expect(s.quietAppsActive, isTrue);
      expect(s.tone, NudgeTone.cheerful);
      expect(s.activeHoursFor(1), isNull);
      expect(s.poseFor(1), isNull);
      expect(s, const NudgeSettings.defaults());
    });

    test('reads each "Suppress when" switch', () {
      final s = nudgeSettingsFromJson({
        'suppress': {'game': true, 'video': false, 'call': true, 'dnd': false},
      });
      expect(s.suppressesGames, isTrue);
      expect(s.suppressesVideo, isFalse);
      expect(s.suppressesCalls, isTrue);
      expect(s.suppressesDnd, isFalse);
    });

    test('Gaming Gate off turns every suppression and Quiet Apps off', () {
      final s = nudgeSettingsFromJson({'gate': false});
      expect(s.gamingGate, isFalse);
      expect(s.suppressesGames, isFalse);
      expect(s.suppressesVideo, isFalse);
      expect(s.suppressesCalls, isFalse);
      expect(s.suppressesDnd, isFalse);
      expect(s.quietAppsActive, isFalse);
    });

    test('reads the tone, and an unknown tone falls back to cheerful', () {
      expect(nudgeSettingsFromJson({'tone': 'chill'}).tone, NudgeTone.chill);
      expect(
        nudgeSettingsFromJson({'tone': 'minimal'}).tone,
        NudgeTone.minimal,
      );
      expect(nudgeSettingsFromJson({'tone': 'loud'}).tone, NudgeTone.cheerful);
    });

    test('reads active hours and the pose per reminder id', () {
      final s = nudgeSettingsFromJson({
        'extras': {
          '7': {'pose': 'curious', 'start': 9 * 60, 'end': 21 * 60},
          '8': {'pose': 'sleep'},
          '9': {'start': 600},
        },
      });
      expect(s.activeHoursFor(7), const ActiveHours(9 * 60, 21 * 60));
      expect(s.poseFor(7), 'peek');
      expect(s.poseFor(8), 'sleepy');
      expect(s.activeHoursFor(8), isNull);
      expect(
        s.activeHoursFor(9),
        isNull,
        reason: 'a start without an end is ignored',
      );
    });

    test("reads the profile name for OJO's chats (D46)", () {
      expect(nudgeSettingsFromJson({'profileName': 'Basty'}).name, 'Basty');
      expect(nudgeSettingsFromJson({}).name, isNull);
      expect(nudgeSettingsFromJson({'profileName': 3}).name, isNull);
    });

    test('ignores malformed values instead of failing', () {
      final s = nudgeSettingsFromJson({
        'gate': 'yes',
        'suppress': 'all',
        'tone': 3,
        'extras': {
          'x': {'start': 1, 'end': 2},
          '5': 'big',
          '6': {'pose': 'dancing', 'start': -5, 'end': 2000},
        },
      });
      expect(s, const NudgeSettings.defaults());
    });
  });

  group('ActiveHours', () {
    DateTime at(int h, int m) => DateTime(2026, 12, 8, h, m);

    test('a daytime window includes its start and excludes its end', () {
      const w = ActiveHours(9 * 60, 21 * 60);
      expect(w.contains(at(8, 59)), isFalse);
      expect(w.contains(at(9, 0)), isTrue);
      expect(w.contains(at(20, 59)), isTrue);
      expect(w.contains(at(21, 0)), isFalse);
    });

    test('a window past midnight wraps around', () {
      const w = ActiveHours(22 * 60, 6 * 60);
      expect(w.contains(at(23, 0)), isTrue);
      expect(w.contains(at(2, 0)), isTrue);
      expect(w.contains(at(6, 0)), isFalse);
      expect(w.contains(at(12, 0)), isFalse);
    });

    test('the same start and end means all day', () {
      expect(const ActiveHours(600, 600).contains(at(3, 0)), isTrue);
    });
  });

  test(
    'FixedNudgeSettings returns what it was given (for brain tests)',
    () async {
      final s = nudgeSettingsFromJson({'tone': 'minimal'});
      expect(await FixedNudgeSettings(s).read(), s);
    },
  );
  test('chats default to sometimes and read off/often (spec 014)', () {
    expect(nudgeSettingsFromJson(const {}).chats, ChatFrequency.sometimes);
    expect(nudgeSettingsFromJson({'chats': 'off'}).chats, ChatFrequency.off);
    expect(
      nudgeSettingsFromJson({'chats': 'often'}).chats,
      ChatFrequency.often,
    );
    expect(nudgeSettingsFromJson({'chats': 7}).chats, ChatFrequency.sometimes);
    expect(
      nudgeSettingsFromJson({'chats': 'off'}),
      isNot(const NudgeSettings.defaults()),
    );
  });
  test('peek spots default to mix and read corner (spec 015)', () {
    expect(nudgeSettingsFromJson(const {}).spots, SpotsMode.mix);
    expect(nudgeSettingsFromJson({'spots': 'corner'}).spots, SpotsMode.corner);
    expect(nudgeSettingsFromJson({'spots': true}).spots, SpotsMode.mix);
    expect(
      nudgeSettingsFromJson({'spots': 'corner'}),
      isNot(const NudgeSettings.defaults()),
    );
  });
}
