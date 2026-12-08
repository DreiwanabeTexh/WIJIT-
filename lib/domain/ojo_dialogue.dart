import 'dart:math';

import '../data/models/reminder.dart';
import '../platform/nudge_settings.dart';
import '../platform/overlay_request.dart';
import 'ojo_state_machine.dart';

/// Picks what OJO says (spec 003, checkpoint 4). Lines are Dev 2's own
/// (`docs/roles/dev2-ojo-lines.md`, D19): change them there and here together.
class OjoDialogue {
  OjoDialogue(this._random);

  /// Injected so tests can use a fixed seed (constitution II).
  final Random _random;

  /// The last line shown per type, so it is not shown twice in a row (D2).
  final _lastLine = <ReminderKind, String>{};

  /// Bedtime is always calm (D5), so it uses the same lines by day and at night.
  static const _bedtime = [
    'Sleepy yet? Tulog na tayo bes. 😴',
    'Good job today, rest ka na baby ❤️',
    'Screens off soon? Sweet dreams. 🌝',
  ];

  static const dayLines = <ReminderKind, List<String>>{
    ReminderKind.water: [
      'Water time! You got this! 💦',
      'Sip sip, hooray! Drink up? 🌊',
      'Your body says: water, please! 💦',
    ],
    ReminderKind.stretch: [
      'Stretch break! Up up up!',
      'Shake it out, gerl 💃',
      'Wiggle time! Quick stretch?',
    ],
    ReminderKind.bedtime: _bedtime,
    ReminderKind.screenTime: [
      'Phone break! Look far away! 👀',
      'Eyes up! Phone down! 👁️👁️',
      "You've been scrolling a while!",
    ],
  };

  static const nightLines = <ReminderKind, List<String>>{
    ReminderKind.water: [
      'A little sip before bed?',
      '0big, 1big, 2big you drink! 😆',
      'Sabi ni Haymitch: Drink up! 😏',
    ],
    ReminderKind.stretch: [
      'Gentle stretch, then rest?',
      'Gonna be gonna be golden, gonna be stretchen! 😻',
      'Hey, we do not want a CS neck! 🥺',
    ],
    ReminderKind.bedtime: _bedtime,
    ReminderKind.screenTime: [
      'Long scroll. Quick break for your eyes?',
      'Sabi ng lolo ko, tumingin ka muna sa malayo.',
      "Eyes can't lie baby, rest mo muna 'yan.",
    ],
  };

  /// Screen time is never held (D7), so it has no welcome-back lines.
  static const welcomeBackLines = <ReminderKind, List<String>>{
    ReminderKind.water: [
      'Welcome back! Water break?',
      'Good game! Now, some water?',
      "You're back! Grab a drink?",
    ],
    ReminderKind.stretch: [
      'Welcome back! Stretch it out?',
      'Nice one! Time to stretch?',
      "You're back! Stand up a bit?",
    ],
    ReminderKind.bedtime: [
      'Welcome back. Pikit na please! 🥺',
      "All done? Let's get cozy.",
    ],
  };

  /// The minimal tone's short lines, used by day, at night and for welcome
  /// back (D26). AI draft in `dev2-ojo-lines.md`, Dev 2 to edit.
  static const minimalLines = <ReminderKind, List<String>>{
    ReminderKind.water: ['Water time.', 'Drink some water.'],
    ReminderKind.stretch: ['Stand and stretch.', 'Stretch break.'],
    ReminderKind.bedtime: ['Bedtime soon.', 'Time to wind down.'],
    ReminderKind.screenTime: [
      'Long scroll. Take a break.',
      'Eyes off the screen.',
    ],
  };

  /// Night is 21:00 up to, not including, 06:00 (D15, D18).
  static bool isNight(DateTime t) => t.hour >= 21 || t.hour < 6;

  /// The bubble for [nudge] at time [now].
  OverlayRequest bubbleFor(
    OjoNudge nudge,
    DateTime now,
    OverlayCorner corner, {
    NudgeTone tone = NudgeTone.cheerful,
    String? pose,
  }) {
    return OverlayRequest(
      pose: _pose(nudge, now, pose),
      text: _line(nudge, now, tone),
      actionLabel: tapMeansDone(nudge.kind) ? 'On it!' : 'In a bit',
      corner: corner,
    );
  }

  /// The user's pick wins by day; at night it becomes sleepy (D28). With no
  /// pick: welcome back is happy (D8), bedtime and night are sleepy (D5),
  /// otherwise OJO peeks.
  static String _pose(OjoNudge nudge, DateTime now, String? picked) {
    if (picked != null) return isNight(now) ? 'sleepy' : picked;
    if (nudge.welcomeBack) return 'happy';
    if (nudge.kind == ReminderKind.bedtime || isNight(now)) return 'sleepy';
    return 'peek';
  }

  String _line(OjoNudge nudge, DateTime now, NudgeTone tone) {
    final mine = nudge.message.trim();
    if (nudge.kind == ReminderKind.custom) {
      return mine.isEmpty ? nudge.title : mine;
    }
    final pool = _pools(nudge, now, tone)[nudge.kind]!;
    // The user's line joins the pool by day in cheerful and chill (D32).
    final mixIn =
        mine.isNotEmpty &&
        tone != NudgeTone.minimal &&
        !nudge.welcomeBack &&
        !isNight(now);
    final last = _lastLine[nudge.kind];
    final choices = [
      for (final line in {...pool, if (mixIn) mine})
        if (line != last) line,
    ];
    return _lastLine[nudge.kind] = choices[_random.nextInt(choices.length)];
  }

  /// Minimal is short everywhere (D26); chill is always calm (D27); welcome
  /// back has its own lines in cheerful and chill.
  static Map<ReminderKind, List<String>> _pools(
    OjoNudge nudge,
    DateTime now,
    NudgeTone tone,
  ) {
    if (tone == NudgeTone.minimal) return minimalLines;
    if (nudge.welcomeBack && welcomeBackLines.containsKey(nudge.kind)) {
      return welcomeBackLines;
    }
    if (tone == NudgeTone.chill || isNight(now)) return nightLines;
    return dayLines;
  }
}
