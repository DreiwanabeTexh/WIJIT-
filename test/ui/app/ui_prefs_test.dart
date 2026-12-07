import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/ui/app/reminder_types.dart';
import 'package:wijit/ui/app/ui_prefs.dart';
import 'package:wijit/ui/widgets/ojo.dart';

class _MemStore implements PrefsStore {
  Map<String, Object?> data = {};
  int saves = 0;
  @override
  Future<Map<String, Object?>> read() async => Map.of(data);
  @override
  Future<void> write(Map<String, Object?> json) async {
    data = Map.of(json);
    saves++;
  }
}

void main() {
  test('defaults match the design', () async {
    final p = await UiPrefs.load(_MemStore());
    expect(p.dark, isFalse);
    expect(p.onboarded, isFalse);
    expect(p.profileName, isNull);
    expect(p.tone, OjoTone.cheerful);
    expect(p.gate, isTrue);
    expect(p.suppress, {
      'game': true,
      'video': true,
      'call': true,
      'dnd': true,
    });
    expect(p.notify, {
      'notifyHard': true,
      'vibrate': true,
      'chime': false,
      'summary': true,
    });
    expect(p.extraFor(5).pose, isNull);
  });

  test('changes persist and reload', () async {
    final store = _MemStore();
    DateTime day() => DateTime(2026, 12, 8, 9);
    final p = await UiPrefs.load(store, now: day);
    p
      ..update(
        (d) => d
          ..dark = true
          ..onboarded = true
          ..profileName = 'Sam'
          ..tone = OjoTone.chill
          ..gate = false,
      )
      ..setSuppress('call', false)
      ..setNotify('chime', true)
      ..setExtra(
        7,
        const ReminderExtra(pose: OjoPose.wave, start: 480, end: 1200),
      )
      ..setNoteTint(3, NoteTint.cream)
      ..setDone(DateTime(2026, 12, 8), 'med:1:0', true)
      ..snooze(9, DateTime(2026, 12, 8, 15));
    await p.flush();

    final again = await UiPrefs.load(store, now: day);
    expect(again.dark, isTrue);
    expect(again.onboarded, isTrue);
    expect(again.profileName, 'Sam');
    expect(again.tone, OjoTone.chill);
    expect(again.gate, isFalse);
    expect(again.suppress['call'], isFalse);
    expect(again.notify['chime'], isTrue);
    expect(again.extraFor(7).pose, OjoPose.wave);
    expect(again.extraFor(7).start, 480);
    expect(again.noteTint(3), NoteTint.cream);
    expect(again.noteTint(4), NoteTint.lav);
    expect(again.isDone(DateTime(2026, 12, 8, 23), 'med:1:0'), isTrue);
    expect(again.isDone(DateTime(2026, 12, 9), 'med:1:0'), isFalse);
    expect(again.snoozedUntil(9), DateTime(2026, 12, 8, 15));
  });

  test('done marks from earlier days are dropped on load', () async {
    final store = _MemStore();
    final p = await UiPrefs.load(store, now: () => DateTime(2026, 12, 8));
    p.setDone(DateTime(2026, 12, 8), 'a', true);
    await p.flush();
    final later = await UiPrefs.load(store, now: () => DateTime(2026, 12, 10));
    expect(later.doneKeys, isEmpty);
  });

  test('a broken file falls back to defaults', () async {
    final store = _MemStore()
      ..data = {'dark': 'yes', 'tone': 42, 'extras': 'nope'};
    final p = await UiPrefs.load(store);
    expect(p.dark, isFalse);
    expect(p.tone, OjoTone.cheerful);
  });

  test('notifies listeners on change', () async {
    final p = await UiPrefs.load(_MemStore());
    var n = 0;
    p.addListener(() => n++);
    p.update((d) => d.dark = true);
    expect(n, 1);
  });
}
