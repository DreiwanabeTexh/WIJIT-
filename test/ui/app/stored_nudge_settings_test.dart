import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/platform/nudge_settings.dart';
import 'package:wijit/ui/app/reminder_types.dart';
import 'package:wijit/ui/app/ui_prefs.dart';
import 'package:wijit/ui/widgets/ojo.dart';

class _MemStore implements PrefsStore {
  Map<String, Object?> data = {};
  @override
  Future<Map<String, Object?>> read() async => Map.of(data);
  @override
  Future<void> write(Map<String, Object?> json) async => data = Map.of(json);
}

void main() {
  test('what the settings screens save is what the brain reads', () async {
    final store = _MemStore();
    final prefs = await UiPrefs.load(store);
    prefs.update((p) {
      p.gate = true;
      p.tone = OjoTone.chill;
    });
    prefs.setSuppress('video', false);
    prefs.setExtra(
      42,
      const ReminderExtra(pose: OjoPose.sleep, start: 8 * 60, end: 22 * 60),
    );
    await prefs.flush();

    final s = await StoredNudgeSettings(store).read();
    expect(s.tone, NudgeTone.chill);
    expect(s.suppressesVideo, isFalse);
    expect(s.suppressesGames, isTrue);
    expect(s.activeHoursFor(42), const ActiveHours(8 * 60, 22 * 60));
    expect(s.poseFor(42), 'sleepy');
  });

  test('every tone and pose in the app has a match for the brain', () {
    for (final t in OjoTone.values) {
      expect(nudgeSettingsFromJson({'tone': t.name}).tone.name, t.name);
    }
    for (final p in OjoPose.values) {
      final s = nudgeSettingsFromJson({
        'extras': {
          '1': {'pose': p.name},
        },
      });
      expect(s.poseFor(1), p.assetPose, reason: p.name);
    }
  });

  test(
    'reads the file fresh every time, so changes in the app reach the brain',
    () async {
      final store = _MemStore();
      final source = StoredNudgeSettings(store);
      expect((await source.read()).gamingGate, isTrue);
      store.data = {'gate': false};
      expect((await source.read()).gamingGate, isFalse);
    },
  );
}
