import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../../platform/nudge_settings.dart';
import '../widgets/ojo.dart';
import 'reminder_types.dart';

/// Where [UiPrefs] lives. The real one is a small JSON file in the app's private folder.
abstract class PrefsStore {
  Future<Map<String, Object?>> read();
  Future<void> write(Map<String, Object?> json);
}

class FilePrefsStore implements PrefsStore {
  Future<File> _file() async =>
      File('${(await getApplicationSupportDirectory()).path}/ui_prefs.json');

  @override
  Future<Map<String, Object?>> read() async {
    try {
      final f = await _file();
      if (!await f.exists()) return {};
      final decoded = jsonDecode(await f.readAsString());
      return decoded is Map<String, Object?> ? decoded : {};
    } catch (_) {
      return {};
    }
  }

  @override
  Future<void> write(Map<String, Object?> json) async {
    final f = await _file();
    final tmp = File('${f.path}.tmp');
    await tmp.writeAsString(jsonEncode(json), flush: true);
    await tmp.rename(f.path);
  }
}

/// The brain's read-only view of these settings (see `lib/platform/nudge_settings.dart`).
/// Reads the file fresh on every call, so it also works in the background engine
/// and always sees the latest change made in the app.
class StoredNudgeSettings implements NudgeSettingsSource {
  StoredNudgeSettings([PrefsStore? store]) : _store = store ?? FilePrefsStore();
  final PrefsStore _store;

  @override
  Future<NudgeSettings> read() async {
    try {
      return nudgeSettingsFromJson(await _store.read());
    } catch (_) {
      return const NudgeSettings.defaults();
    }
  }
}

/// Note card colours from the design.
enum NoteTint { lav, lilac, cream }

/// Per-reminder look the data layer does not store yet: OJO's pose and a soft
/// reminder's active hours (minutes of day).
@immutable
class ReminderExtra {
  const ReminderExtra({this.pose, this.start, this.end});
  final OjoPose? pose;
  final int? start, end;

  Map<String, Object?> toJson() => {
    'pose': pose?.name,
    'start': start,
    'end': end,
  };
  static ReminderExtra fromJson(Object? j) {
    if (j is! Map) return const ReminderExtra();
    return ReminderExtra(
      pose: j['pose'] is String ? OjoPose.fromName(j['pose'] as String) : null,
      start: j['start'] is int ? j['start'] as int : null,
      end: j['end'] is int ? j['end'] as int : null,
    );
  }
}

/// UI-only preferences that have no column in Dev 3's database yet (dark mode,
/// the local profile name, OJO's tone, Gaming Gate switches, note colours...).
///
/// Everything stays on the phone: one JSON file in the app's private folder,
/// excluded from backups like the rest of the app data. No account, no network.
class UiPrefs extends ChangeNotifier {
  UiPrefs._(this._store, this._now);

  final PrefsStore _store;
  final DateTime Function() _now;

  bool dark = false;
  bool onboarded = false;
  String? profileName;
  OjoTone tone = OjoTone.cheerful;

  /// How often OJO chats between reminders (spec 014); the brain reads it.
  ChatFrequency chats = ChatFrequency.sometimes;

  /// Where OJO may peek (spec 015); the brain reads it.
  SpotsMode spots = SpotsMode.mix;
  bool gate = true;
  final Map<String, bool> suppress = {
    'game': true,
    'video': true,
    'call': true,
    'dnd': true,
  };
  final Map<String, bool> notify = {
    'notifyHard': true,
    'vibrate': true,
    'chime': false,
    'summary': true,
  };
  final List<WjType> picked = [
    WjType.water,
    WjType.stretch,
    WjType.screen,
    WjType.meds,
  ];
  final Map<int, ReminderExtra> _extras = {};
  final Map<int, NoteTint> _tints = {};
  final Set<String> doneKeys = {};
  final Map<int, DateTime> _snoozed = {};

  Timer? _debounce;
  Future<void>? _pending;

  static Future<UiPrefs> load(
    PrefsStore store, {
    DateTime Function()? now,
  }) async {
    final p = UiPrefs._(store, now ?? DateTime.now);
    p._fromJson(await store.read());
    return p;
  }

  /// An in-memory instance for tests and for when storage is unavailable.
  static UiPrefs memory() => UiPrefs._(_NullStore(), DateTime.now);

  static String _day(DateTime d) => '${d.year}-${d.month}-${d.day}';

  void _fromJson(Map<String, Object?> j) {
    T? as<T>(Object? v) => v is T ? v : null;
    dark = as<bool>(j['dark']) ?? dark;
    onboarded = as<bool>(j['onboarded']) ?? onboarded;
    profileName = as<String>(j['profileName']);
    tone = OjoTone.values.where((t) => t.name == j['tone']).firstOrNull ?? tone;
    chats =
        ChatFrequency.values.where((c) => c.name == j['chats']).firstOrNull ??
        chats;
    spots =
        SpotsMode.values.where((m) => m.name == j['spots']).firstOrNull ??
        spots;
    gate = as<bool>(j['gate']) ?? gate;
    for (final (map, key) in [(suppress, 'suppress'), (notify, 'notify')]) {
      final m = as<Map>(j[key]);
      m?.forEach((k, v) {
        if (map.containsKey(k) && v is bool) map[k as String] = v;
      });
    }
    final pk = as<List>(j['picked']);
    if (pk != null) {
      picked
        ..clear()
        ..addAll(WjType.values.where((t) => pk.contains(t.name)));
    }
    as<Map>(j['extras'])?.forEach((k, v) {
      final id = int.tryParse('$k');
      if (id != null) _extras[id] = ReminderExtra.fromJson(v);
    });
    as<Map>(j['tints'])?.forEach((k, v) {
      final id = int.tryParse('$k');
      final t = NoteTint.values.where((t) => t.name == v).firstOrNull;
      if (id != null && t != null) _tints[id] = t;
    });
    final today = _day(_now());
    for (final k in as<List>(j['done']) ?? const []) {
      if (k is String && k.startsWith('$today|')) doneKeys.add(k);
    }
    as<Map>(j['snoozed'])?.forEach((k, v) {
      final id = int.tryParse('$k');
      final at = v is String ? DateTime.tryParse(v) : null;
      if (id != null && at != null) _snoozed[id] = at;
    });
  }

  Map<String, Object?> toJson() => {
    'dark': dark,
    'onboarded': onboarded,
    'profileName': profileName,
    'tone': tone.name,
    'chats': chats.name,
    'spots': spots.name,
    'gate': gate,
    'suppress': suppress,
    'notify': notify,
    'picked': [for (final t in picked) t.name],
    'extras': {for (final e in _extras.entries) '${e.key}': e.value.toJson()},
    'tints': {for (final e in _tints.entries) '${e.key}': e.value.name},
    'done': doneKeys.toList(),
    'snoozed': {
      for (final e in _snoozed.entries) '${e.key}': e.value.toIso8601String(),
    },
  };

  void _changed() {
    notifyListeners();
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), flush);
  }

  /// Writes now (also called automatically shortly after each change).
  Future<void> flush() {
    _debounce?.cancel();
    return _pending = _store.write(toJson()).catchError((Object e) {
      debugPrint('UI_PREFS_WRITE_FAILED ${e.runtimeType}');
    });
  }

  /// Batch edit of the plain fields.
  void update(void Function(UiPrefs p) edit) {
    edit(this);
    _changed();
  }

  void setSuppress(String reason, bool on) {
    suppress[reason] = on;
    _changed();
  }

  void setNotify(String key, bool on) {
    notify[key] = on;
    _changed();
  }

  void setPicked(Iterable<WjType> types) {
    picked
      ..clear()
      ..addAll(types);
    _changed();
  }

  ReminderExtra extraFor(int reminderId) =>
      _extras[reminderId] ?? const ReminderExtra();

  void setExtra(int reminderId, ReminderExtra extra) {
    _extras[reminderId] = extra;
    _changed();
  }

  NoteTint noteTint(int noteId) => _tints[noteId] ?? NoteTint.lav;

  void setNoteTint(int noteId, NoteTint tint) {
    _tints[noteId] = tint;
    _changed();
  }

  bool isDone(DateTime day, String key) =>
      doneKeys.contains('${_day(day)}|$key');

  void setDone(DateTime day, String key, bool done) {
    final k = '${_day(day)}|$key';
    done ? doneKeys.add(k) : doneKeys.remove(k);
    _changed();
  }

  DateTime? snoozedUntil(int nudgeId) => _snoozed[nudgeId];

  void snooze(int nudgeId, DateTime? until) {
    until == null ? _snoozed.remove(nudgeId) : _snoozed[nudgeId] = until;
    _changed();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    if (_pending == null) flush();
    super.dispose();
  }
}

class _NullStore implements PrefsStore {
  @override
  Future<Map<String, Object?>> read() async => {};
  @override
  Future<void> write(Map<String, Object?> json) async {}
}
