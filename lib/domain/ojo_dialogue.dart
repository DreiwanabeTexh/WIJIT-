import 'dart:math';

import '../data/models/reminder.dart';
import '../platform/nudge_settings.dart';
import '../platform/overlay_request.dart';
import 'ojo_chat.dart';
import 'ojo_stage.dart';
import 'ojo_state_machine.dart';

/// Picks what OJO says (spec 003, checkpoint 4). Lines are Dev 2's own
/// (`docs/roles/dev2-ojo-lines.md`, D19): change them there and here together.
class OjoDialogue {
  OjoDialogue(this._random) : _stages = StagePicker(_random);

  final StagePicker _stages;

  /// Injected so tests can use a fixed seed (constitution II).
  final Random _random;

  /// The last line shown per type, so it is not shown twice in a row (D2).
  final _lastLine = <ReminderKind, String>{};

  /// Lines said since the type's pool last ran out: each line once before any
  /// repeats, like a shuffled deck (the "too repetitive" day test).
  final _said = <ReminderKind, Set<String>>{};

  /// Bedtime is always calm (D5), so it uses the same lines by day and at night.
  static const _bedtime = [
    'Sleepy yet? Tulog na tayo bes. 😴',
    'Good job today, rest ka na baby ❤️',
    'Screens off soon? Sweet dreams. 🌝',
    'Go to sleep, little mockingjay. 🐦',
    'Puyat is not the way, bes. 😴',
    'Kahit si Spider-Man natutulog, teh. 🕷️',
    'Matulog ka na, hindi ka si Batman. 🦇',
    'Hi gerl. Pikit na, seryoso pls. 🥺',
    'Sleep or ma-evict ka sa bahay ni Kuya! 🏠',
  ];

  static const dayLines = <ReminderKind, List<String>>{
    ReminderKind.water: [
      'Water time! You got this! 💦',
      'Sip sip, hooray! Drink up? 🌊',
      'Your body says: water, please! 💦',
      "Cup's ready! Sip with me? 🥤",
      'Even Thanos needs a water break. 💜',
      'Snow lands on top. Drink water. ❄️',
      'Tubig muna, hindi puro iced coffee! ☕',
      'Tubig check! Stay fresh, bes! 💦',
      'Sabi ng baso mo, inom ka na raw, bes. 🥛',
      'Pantropiko oh, drink a bit naman oh ☀️',
      'Tubig muna bago mag-relapse, hey! 💧',
    ],
    ReminderKind.stretch: [
      'Stretch break! Up up up!',
      'Shake it out, gerl 💃',
      'Wiggle time! Quick stretch?',
      'Hi hi! Wave those arms up! 👋',
      'I volunteer as stretch tribute! ✌️',
      'Hulk stretch! Unfold that spine! 💚',
      "Stand up, 'wag puro shrimp posture! 🦐",
      'Posture check! Hindi ka letter C. 🧍',
      'Tala, tala, tala! Stretch arms up! ⭐',
      'Gento, gento, mag-stretch! 💪',
      'Stretch ka muna like Dingdong Dantes 🕺',
    ],
    ReminderKind.bedtime: _bedtime,
    ReminderKind.screenTime: [
      'Phone break! Look far away! 👀',
      'Eyes up! Phone down! 👁️👁️',
      "You've been scrolling a while!",
      "I'll hold the phone. Break ka muna!",
      'I can do this all day... ikaw, hindi! 📱',
      'Your eyes are begging for mercy na. 👁️',
      "Tama na scroll, 'di siya magcha-chat. 📵",
      'Time to recharge your batteries! 🔋',
      'Eyes up! Look at something green! 🌿',
    ],
  };

  static const nightLines = <ReminderKind, List<String>>{
    ReminderKind.water: [
      'A little sip before bed?',
      '0big, 1big, 2big you drink! 😆',
      'Sabi ni Haymitch: Drink up! 😏',
      'Little sip from my cup, then sleep. 🌙',
    ],
    ReminderKind.stretch: [
      'Gentle stretch, then rest?',
      'Gonna be golden, gonna be stretchen! 😻',
      'Hey, we do not want a CS neck! 🥺',
    ],
    ReminderKind.bedtime: _bedtime,
    ReminderKind.screenTime: [
      'Long scroll. Quick break for your eyes?',
      'Sabi ni lolo: tingin ka sa malayo.',
      "Eyes can't lie baby, rest mo muna 'yan.",
      "I'll hold the phone. Sleep na? 📱",
      'Doomscrolling at this hour? Jail. 🚔',
      'Rest those pretty eyes muna! 👀',
    ],
  };

  /// The one peek after an ignored bubble (D14): no guilt, no pressure (D34).
  /// Every tone but minimal, by day and at night.
  static const retryLines = <ReminderKind, List<String>>{
    ReminderKind.water: [
      'Still here! No rush 💧',
      'Psst, your cup is waiting. 🥤',
    ],
    ReminderKind.stretch: [
      'Still here! Stretch when ready.',
      'No rush. Quick wiggle later? 👋',
    ],
    ReminderKind.bedtime: [
      'No rush. Rest when you can. 🌙',
      'Still here, whenever ready. 😴',
    ],
    ReminderKind.screenTime: [
      'Still here. Break when ready. 📱',
      'No rush. Eyes up in a bit? 👀',
    ],
  };

  /// Screen time is never held (D7), so it has no welcome-back lines.
  static const welcomeBackLines = <ReminderKind, List<String>>{
    ReminderKind.water: [
      'Welcome back! Water break?',
      'Good game! Now, some water?',
      "You're back! Grab a drink?",
      "GG! Here's your cup. 🥤",
      'Welcome back! Isang shot ng tubig! 🥤',
    ],
    ReminderKind.stretch: [
      'Welcome back! Stretch it out?',
      'Nice one! Time to stretch?',
      "You're back! Stand up a bit?",
      'Nice game! Un-shrimp your back! 🦐',
      'Victory! Now stand and stretch! 🏆',
    ],
    ReminderKind.bedtime: [
      'Welcome back. Pikit na please! 🥺',
      "All done? Let's get cozy.",
    ],
  };

  /// The minimal tone's short lines, used by day, at night and for welcome
  /// back (D26). AI draft in `dev2-ojo-lines.md`, Dev 2 to edit.
  /// Stretch while lying down (spec 016, D45): moves you can do in bed, in
  /// place of the posture lines. AI draft, Dev 2 to edit.
  static const lyingLines = <ReminderKind, List<String>>{
    ReminderKind.stretch: [
      'Nakahiga? Flex your toes 10 times! 🦶',
      'Comfy? Roll your ankles a little. 🛌',
      'Arms up high, then relax. Ahh~ 🙆',
      'Hug your knees, then let go. 🤗',
      'Phone down a sec, rest your neck. 🛌',
    ],
  };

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
    bool retry = false,
    SpotsMode spots = SpotsMode.corner,
    bool lyingDown = false,
  }) {
    // Corner-only keeps the old request, with no stage (spec 015 AC1, AC4).
    final mix = spots == SpotsMode.mix;
    // A chat has its own looks (spec 014 AC6); there are no chats at night.
    final chat = nudge.chat;
    if (chat != null) {
      final bubble = chatBubble(chat, corner);
      if (!mix) return bubble;
      return bubble.copyWith(
        stage: _stages.pick(
          chat: true,
          // A heads-up stays put like a joke: no walking by (D48).
          needsTap: chat.punchline != null || chat.kind == ChatKind.headsUp,
          mode: spots,
          now: now,
        ),
      );
    }
    final request = OverlayRequest(
      pose: _pose(nudge, now, pose),
      text: _line(nudge, now, tone, retry, lyingDown),
      actionLabel: tapMeansDone(nudge.kind) ? 'On it!' : 'In a bit',
      corner: corner,
      prop: props[nudge.kind],
    );
    if (!mix) return request;
    final calm = retry || nudge.welcomeBack || isNight(now);
    return request.copyWith(
      stage: _stages.pick(chat: false, calm: calm, mode: spots, now: now),
    );
  }

  /// What OJO holds up, always, whatever the pose or hour (D35).
  static const props = {
    ReminderKind.water: 'cup',
    ReminderKind.screenTime: 'phone',
  };

  /// Each type's pose by day (D35). 'happy' is the wave picture.
  static const _dayPoses = {
    ReminderKind.water: 'talk',
    ReminderKind.screenTime: 'talk',
    ReminderKind.stretch: 'happy',
  };

  /// The user's pick wins by day; at night it becomes sleepy (D28). With no
  /// pick: welcome back is happy (D8), bedtime and night are sleepy (D5),
  /// otherwise the type's pose (D35), or a peek for custom reminders.
  static String _pose(OjoNudge nudge, DateTime now, String? picked) {
    if (picked != null) return isNight(now) ? 'sleepy' : picked;
    if (nudge.welcomeBack) return 'happy';
    if (nudge.kind == ReminderKind.bedtime || isNight(now)) return 'sleepy';
    return _dayPoses[nudge.kind] ?? 'peek';
  }

  String _line(
    OjoNudge nudge,
    DateTime now,
    NudgeTone tone,
    bool retry,
    bool lyingDown,
  ) {
    final mine = nudge.message.trim();
    if (nudge.kind == ReminderKind.custom) {
      return mine.isEmpty ? nudge.title : mine;
    }
    final lying =
        lyingDown &&
        tone != NudgeTone.minimal &&
        lyingLines.containsKey(nudge.kind);
    final pool = lying
        ? lyingLines[nudge.kind]!
        : _pools(nudge, now, tone, retry)[nudge.kind]!;
    // The user's line joins the pool by day in cheerful and chill (D32).
    final mixIn =
        mine.isNotEmpty &&
        tone != NudgeTone.minimal &&
        !retry &&
        !nudge.welcomeBack &&
        !lying &&
        !isNight(now);
    final last = _lastLine[nudge.kind];
    final all = {...pool, if (mixIn) mine};
    final said = _said.putIfAbsent(nudge.kind, () => {});
    var choices = [
      for (final line in all)
        if (line != last && !said.contains(line)) line,
    ];
    if (choices.isEmpty) {
      said.clear(); // the deck ran out: shuffle it again
      choices = [
        for (final line in all)
          if (line != last) line,
      ];
    }
    if (choices.isEmpty) choices = [...all];
    final line = choices[_random.nextInt(choices.length)];
    said.add(line);
    return _lastLine[nudge.kind] = line;
  }

  /// Minimal is short everywhere (D26); the retry says "no rush" (D34); chill
  /// is always calm (D27); welcome back has its own lines in cheerful and chill.
  static Map<ReminderKind, List<String>> _pools(
    OjoNudge nudge,
    DateTime now,
    NudgeTone tone,
    bool retry,
  ) {
    if (tone == NudgeTone.minimal) return minimalLines;
    if (retry) return retryLines;
    if (nudge.welcomeBack && welcomeBackLines.containsKey(nudge.kind)) {
      return welcomeBackLines;
    }
    if (tone == NudgeTone.chill || isNight(now)) return nightLines;
    return dayLines;
  }
}
