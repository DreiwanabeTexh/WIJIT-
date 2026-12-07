import 'dart:math';

import '../data/models/reminder.dart';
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

  /// Night is 21:00 up to, not including, 06:00 (D15, D18).
  static bool isNight(DateTime t) => t.hour >= 21 || t.hour < 6;

  /// The bubble for [nudge] at time [now].
  OverlayRequest bubbleFor(OjoNudge nudge, DateTime now, OverlayCorner corner) {
    return OverlayRequest(
      pose: _pose(nudge, now),
      text: _line(nudge, now),
      actionLabel: tapMeansDone(nudge.kind) ? 'On it!' : 'In a bit',
      corner: corner,
    );
  }

  /// Welcome back is happy (D8); bedtime and night are sleepy (D5); otherwise OJO peeks.
  static String _pose(OjoNudge nudge, DateTime now) {
    if (nudge.welcomeBack) return 'happy';
    if (nudge.kind == ReminderKind.bedtime || isNight(now)) return 'sleepy';
    return 'peek';
  }

  String _line(OjoNudge nudge, DateTime now) {
    if (nudge.kind == ReminderKind.custom) return nudge.title;
    final pools = nudge.welcomeBack && welcomeBackLines.containsKey(nudge.kind)
        ? welcomeBackLines
        : (isNight(now) ? nightLines : dayLines);
    final last = _lastLine[nudge.kind];
    final choices = [
      for (final line in pools[nudge.kind]!)
        if (line != last) line,
    ];
    return _lastLine[nudge.kind] = choices[_random.nextInt(choices.length)];
  }
}
