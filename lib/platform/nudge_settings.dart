/// The user's nudge settings, read-only, for OJO's brain (`lib/domain/`).
///
/// Pure Dart (no Flutter imports), like `ContextSnapshot`, so the domain may
/// use it. The settings screens save these in the app's private `ui_prefs.json`
/// (`lib/ui/app/ui_prefs.dart`); `StoredNudgeSettings` there reads that file
/// fresh each time, so a change in the app reaches the background engine.
library;

/// OJO's voice, picked in Settings > OJO & peek (selects a line pool, D2).
enum NudgeTone { cheerful, chill, minimal }

/// How often OJO drops in with a chat between reminders (spec 014).
enum ChatFrequency { off, sometimes, often }

/// Where OJO may show up (spec 015): only the corner, or a mix of spots and moves.
enum SpotsMode { corner, mix }

/// A soft reminder's active hours, in minutes after midnight. The start is
/// inside, the end is not. A window may pass midnight (22:00 to 06:00); the
/// same start and end means all day.
class ActiveHours {
  const ActiveHours(this.startMinute, this.endMinute);

  final int startMinute;
  final int endMinute;

  bool contains(DateTime time) {
    final m = time.hour * 60 + time.minute;
    if (startMinute == endMinute) return true;
    if (startMinute < endMinute) return m >= startMinute && m < endMinute;
    return m >= startMinute || m < endMinute;
  }

  @override
  bool operator ==(Object other) =>
      other is ActiveHours &&
      other.startMinute == startMinute &&
      other.endMinute == endMinute;

  @override
  int get hashCode => Object.hash(startMinute, endMinute);

  @override
  String toString() => 'ActiveHours($startMinute, $endMinute)';
}

/// The hours the app shows for a repeating reminder with none saved (9:00 to
/// 21:00). The brain applies the same, so what the user sees is what happens.
const defaultActiveHours = ActiveHours(9 * 60, 21 * 60);

/// What the user chose. Use the `suppresses*` and [quietAppsActive] getters:
/// they already apply the Gaming Gate master switch (off = never suppress).
class NudgeSettings {
  const NudgeSettings({
    required this.gamingGate,
    required this.suppressWhenGaming,
    required this.suppressWhenVideo,
    required this.suppressWhenCall,
    required this.suppressWhenDnd,
    required this.tone,
    this.activeHours = const {},
    this.poses = const {},
    this.chats = ChatFrequency.sometimes,
    this.spots = SpotsMode.mix,
    this.name,
  });

  /// The app's defaults (also used when the file is missing or unreadable).
  const NudgeSettings.defaults()
    : gamingGate = true,
      suppressWhenGaming = true,
      suppressWhenVideo = true,
      suppressWhenCall = true,
      suppressWhenDnd = true,
      tone = NudgeTone.cheerful,
      activeHours = const {},
      poses = const {},
      chats = ChatFrequency.sometimes,
      spots = SpotsMode.mix,
      name = null;

  /// Master switch in Quiet Apps.
  final bool gamingGate;

  /// The raw "Suppress when" switches (prefer the getters below).
  final bool suppressWhenGaming;
  final bool suppressWhenVideo;
  final bool suppressWhenCall;
  final bool suppressWhenDnd;

  final NudgeTone tone;

  /// By reminder id. Missing means [defaultActiveHours] for a repeating
  /// reminder and no limit for a timed one (see the brain's `_hoursFor`).
  final Map<int, ActiveHours> activeHours;

  /// Overlay pose key (`idle`, `peek`, `happy`, `sleepy`...) by reminder id.
  final Map<int, String> poses;

  /// How often OJO chats between reminders (spec 014).
  final ChatFrequency chats;

  /// Where OJO may show up (spec 015).
  final SpotsMode spots;

  /// The profile name, for OJO's named chats (D46). Stays on the phone.
  final String? name;

  bool get suppressesGames => gamingGate && suppressWhenGaming;
  bool get suppressesVideo => gamingGate && suppressWhenVideo;
  bool get suppressesCalls => gamingGate && suppressWhenCall;
  bool get suppressesDnd => gamingGate && suppressWhenDnd;

  /// Quiet Apps are treated like a game (D4), so the same master switch applies.
  bool get quietAppsActive => gamingGate;

  ActiveHours? activeHoursFor(int reminderId) => activeHours[reminderId];
  String? poseFor(int reminderId) => poses[reminderId];

  @override
  bool operator ==(Object other) =>
      other is NudgeSettings &&
      other.gamingGate == gamingGate &&
      other.suppressWhenGaming == suppressWhenGaming &&
      other.suppressWhenVideo == suppressWhenVideo &&
      other.suppressWhenCall == suppressWhenCall &&
      other.suppressWhenDnd == suppressWhenDnd &&
      other.tone == tone &&
      _mapEq(other.activeHours, activeHours) &&
      _mapEq(other.poses, poses) &&
      other.chats == chats &&
      other.spots == spots &&
      other.name == name;

  @override
  int get hashCode => Object.hash(
    gamingGate,
    suppressWhenGaming,
    suppressWhenVideo,
    suppressWhenCall,
    suppressWhenDnd,
    tone,
    Object.hashAllUnordered(
      activeHours.entries.map((e) => Object.hash(e.key, e.value)),
    ),
    Object.hashAllUnordered(
      poses.entries.map((e) => Object.hash(e.key, e.value)),
    ),
    chats,
    spots,
    name,
  );

  static bool _mapEq<K, V>(Map<K, V> a, Map<K, V> b) =>
      a.length == b.length && a.entries.every((e) => b[e.key] == e.value);

  @override
  String toString() =>
      'NudgeSettings(gate: $gamingGate, game: $suppressWhenGaming, '
      'video: $suppressWhenVideo, call: $suppressWhenCall, dnd: $suppressWhenDnd, '
      'tone: ${tone.name}, activeHours: $activeHours, poses: $poses, '
      'chats: ${chats.name}, spots: ${spots.name}, name: $name)';
}

/// Where the brain gets the settings. Tests use [FixedNudgeSettings].
abstract class NudgeSettingsSource {
  Future<NudgeSettings> read();
}

class FixedNudgeSettings implements NudgeSettingsSource {
  const FixedNudgeSettings(this.settings);
  final NudgeSettings settings;
  @override
  Future<NudgeSettings> read() async => settings;
}

/// The app's pose names (`OjoPose` in the UI) to overlay pose keys.
const _poseKeys = {
  'neutral': 'idle',
  'wave': 'happy',
  'curious': 'peek',
  'sleep': 'sleepy',
  'talk': 'talk',
  'shh': 'shh',
};

/// Parses `ui_prefs.json`. Anything missing or malformed keeps its default.
NudgeSettings nudgeSettingsFromJson(Map<String, Object?> json) {
  const d = NudgeSettings.defaults();
  bool flag(Object? v, bool fallback) => v is bool ? v : fallback;
  final suppress = json['suppress'];
  Object? sw(String key) => suppress is Map ? suppress[key] : null;

  final hours = <int, ActiveHours>{};
  final poses = <int, String>{};
  final extras = json['extras'];
  if (extras is Map) {
    extras.forEach((k, v) {
      final id = int.tryParse('$k');
      if (id == null || v is! Map) return;
      final start = v['start'], end = v['end'];
      bool minute(Object? m) => m is int && m >= 0 && m < 24 * 60;
      if (minute(start) && minute(end)) {
        hours[id] = ActiveHours(start as int, end as int);
      }
      final pose = _poseKeys[v['pose']];
      if (pose != null) poses[id] = pose;
    });
  }

  return NudgeSettings(
    gamingGate: flag(json['gate'], d.gamingGate),
    suppressWhenGaming: flag(sw('game'), d.suppressWhenGaming),
    suppressWhenVideo: flag(sw('video'), d.suppressWhenVideo),
    suppressWhenCall: flag(sw('call'), d.suppressWhenCall),
    suppressWhenDnd: flag(sw('dnd'), d.suppressWhenDnd),
    tone:
        NudgeTone.values.where((t) => t.name == json['tone']).firstOrNull ??
        d.tone,
    activeHours: hours,
    poses: poses,
    chats:
        ChatFrequency.values
            .where((c) => c.name == json['chats'])
            .firstOrNull ??
        d.chats,
    spots:
        SpotsMode.values.where((m) => m.name == json['spots']).firstOrNull ??
        d.spots,
    name: json['profileName'] is String ? json['profileName'] as String : null,
  );
}
