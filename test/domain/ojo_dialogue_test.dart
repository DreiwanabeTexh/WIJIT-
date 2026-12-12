import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/models/reminder.dart';
import 'package:wijit/domain/ojo_chat.dart';
import 'package:wijit/domain/ojo_dialogue.dart';
import 'package:wijit/domain/ojo_state_machine.dart';
import 'package:wijit/overlay/ojo_poses.dart';
import 'package:wijit/platform/nudge_settings.dart';
import 'package:wijit/platform/overlay_request.dart';

final day = DateTime(2026, 12, 8, 10);
final night = DateTime(2026, 12, 8, 22);
const corner = OverlayCorner.bottomRight;

OjoNudge nudge(
  ReminderKind kind, {
  String title = 'x',
  String message = '',
  bool welcomeBack = false,
}) => OjoNudge(
  reminderId: 1,
  kind: kind,
  title: title,
  message: message,
  welcomeBack: welcomeBack,
);

const lineKinds = [
  ReminderKind.water,
  ReminderKind.stretch,
  ReminderKind.bedtime,
  ReminderKind.screenTime,
];

void main() {
  lyingDownTests();
  late OjoDialogue dialogue;
  setUp(() => dialogue = OjoDialogue(Random(1)));

  group('a line for every soft type (US3 scenarios 1, 7, FR-014, FR-018)', () {
    for (final kind in lineKinds) {
      test('${kind.name} by day comes from its day lines', () {
        final text = dialogue.bubbleFor(nudge(kind), day, corner).text;
        expect(OjoDialogue.dayLines[kind], contains(text));
      });

      test('${kind.name} at night comes from its night lines', () {
        final text = dialogue.bubbleFor(nudge(kind), night, corner).text;
        expect(OjoDialogue.nightLines[kind], contains(text));
      });
    }

    for (final kind in [
      ReminderKind.water,
      ReminderKind.stretch,
      ReminderKind.bedtime,
    ]) {
      test(
        '${kind.name} after being busy comes from its welcome-back lines',
        () {
          final text = dialogue
              .bubbleFor(nudge(kind, welcomeBack: true), day, corner)
              .text;
          expect(OjoDialogue.welcomeBackLines[kind], contains(text));
        },
      );
    }

    test('every pool has 2-12 non-empty lines', () {
      for (final pools in [
        OjoDialogue.dayLines,
        OjoDialogue.nightLines,
        OjoDialogue.welcomeBackLines,
      ]) {
        for (final lines in pools.values) {
          expect(lines.length, inInclusiveRange(2, 12)); // D36, D40
          expect(lines.every((l) => l.trim().isNotEmpty), isTrue);
        }
      }
    });

    test('a custom reminder says the title the user typed', () {
      final text = dialogue
          .bubbleFor(
            nudge(ReminderKind.custom, title: 'Feed the cat'),
            day,
            corner,
          )
          .text;
      expect(text, 'Feed the cat');
    });
  });

  group('variety (US3 scenarios 2-3, FR-015)', () {
    List<String> picks(OjoDialogue d, ReminderKind kind, int n) => [
      for (var i = 0; i < n; i++) d.bubbleFor(nudge(kind), day, corner).text,
    ];

    test('the same seed gives the same lines', () {
      expect(
        picks(OjoDialogue(Random(7)), ReminderKind.water, 10),
        picks(OjoDialogue(Random(7)), ReminderKind.water, 10),
      );
    });

    for (final kind in lineKinds) {
      test('${kind.name} never shows the same line twice in a row', () {
        final lines = picks(dialogue, kind, 50);
        for (var i = 1; i < lines.length; i++) {
          expect(lines[i], isNot(lines[i - 1]), reason: 'pick $i repeated');
        }
      });
    }

    for (final kind in lineKinds) {
      test('${kind.name} says every day line once before any repeats', () {
        final pool = OjoDialogue.dayLines[kind]!.toSet();
        for (var round = 0; round < 4; round++) {
          final lines = picks(dialogue, kind, pool.length);
          expect(lines.toSet(), pool, reason: 'round $round');
        }
      });
    }

    test('no repeat across day and night for the same type', () {
      // Bedtime uses the same lines at any hour, so the switch must not repeat either.
      for (var i = 0; i < 20; i++) {
        final a = dialogue
            .bubbleFor(nudge(ReminderKind.bedtime), day, corner)
            .text;
        final b = dialogue
            .bubbleFor(nudge(ReminderKind.bedtime), night, corner)
            .text;
        expect(b, isNot(a));
      }
    });
  });

  group('pose (US3 scenarios 4-5, FR-016, D5, D15, D18)', () {
    String pose(OjoNudge n, DateTime t) =>
        dialogue.bubbleFor(n, t, corner).pose;

    test('by day each type has its pose (D35)', () {
      final table = {
        ReminderKind.water: 'talk',
        ReminderKind.screenTime: 'talk',
        ReminderKind.stretch: 'happy', // the wave
        ReminderKind.custom: 'peek',
      };
      table.forEach((kind, p) {
        expect(pose(nudge(kind), day), p, reason: kind.name);
      });
    });

    test('bedtime is sleepy even by day', () {
      expect(pose(nudge(ReminderKind.bedtime), day), 'sleepy');
    });

    final boundaries = <String, (DateTime, String)>{
      '20:59 is day': (DateTime(2026, 12, 8, 20, 59), 'talk'),
      '21:00 is night': (DateTime(2026, 12, 8, 21), 'sleepy'),
      '05:59 is night': (DateTime(2026, 12, 9, 5, 59), 'sleepy'),
      '06:00 is day': (DateTime(2026, 12, 9, 6), 'talk'),
    };
    boundaries.forEach((name, c) {
      test(name, () {
        expect(pose(nudge(ReminderKind.water), c.$1), c.$2);
      });
    });

    test('night lines are used from 21:00 and day lines from 06:00', () {
      final at21 = dialogue
          .bubbleFor(
            nudge(ReminderKind.water),
            DateTime(2026, 12, 8, 21),
            corner,
          )
          .text;
      final at6 = dialogue
          .bubbleFor(
            nudge(ReminderKind.water),
            DateTime(2026, 12, 9, 6),
            corner,
          )
          .text;
      expect(OjoDialogue.nightLines[ReminderKind.water], contains(at21));
      expect(OjoDialogue.dayLines[ReminderKind.water], contains(at6));
    });

    test('welcome back is happy, by day and at night', () {
      expect(pose(nudge(ReminderKind.water, welcomeBack: true), day), 'happy');
      expect(
        pose(nudge(ReminderKind.bedtime, welcomeBack: true), night),
        'happy',
      );
    });

    test('every pose used is one of the real pose pictures', () {
      for (final p in ['peek', 'sleepy', 'happy', 'talk']) {
        expect(ojoPoses, contains(p));
      }
    });
  });

  group('button and corner (US3 scenario 6, FR-017, D13)', () {
    test('water, stretch and custom say "On it!"', () {
      for (final kind in [
        ReminderKind.water,
        ReminderKind.stretch,
        ReminderKind.custom,
      ]) {
        expect(
          dialogue.bubbleFor(nudge(kind), day, corner).actionLabel,
          'On it!',
          reason: kind.name,
        );
      }
    });

    test('bedtime and screen time say "In a bit"', () {
      for (final kind in [ReminderKind.bedtime, ReminderKind.screenTime]) {
        expect(
          dialogue.bubbleFor(nudge(kind), day, corner).actionLabel,
          'In a bit',
          reason: kind.name,
        );
      }
    });

    test('the corner from settings is passed through', () {
      expect(
        dialogue
            .bubbleFor(nudge(ReminderKind.water), day, OverlayCorner.bottomLeft)
            .corner,
        OverlayCorner.bottomLeft,
      );
    });
  });

  group('tone (task A, D26, D27)', () {
    String say(
      ReminderKind kind,
      DateTime when,
      NudgeTone tone, {
      bool welcomeBack = false,
    }) => dialogue
        .bubbleFor(
          nudge(kind, welcomeBack: welcomeBack),
          when,
          corner,
          tone: tone,
        )
        .text;

    for (final kind in lineKinds) {
      test('cheerful ${kind.name} by day uses the day lines', () {
        expect(
          OjoDialogue.dayLines[kind],
          contains(say(kind, day, NudgeTone.cheerful)),
        );
      });

      test('chill ${kind.name} by day uses the calm night lines (D27)', () {
        expect(
          OjoDialogue.nightLines[kind],
          contains(say(kind, day, NudgeTone.chill)),
        );
      });

      for (final when in [day, night]) {
        test(
          'minimal ${kind.name} at ${when.hour}:00 uses the short lines',
          () {
            expect(
              OjoDialogue.minimalLines[kind],
              contains(say(kind, when, NudgeTone.minimal)),
            );
          },
        );
      }
    }

    test('chill welcome back uses the same lines as cheerful', () {
      expect(
        OjoDialogue.welcomeBackLines[ReminderKind.water],
        contains(
          say(ReminderKind.water, day, NudgeTone.chill, welcomeBack: true),
        ),
      );
    });

    test('minimal welcome back uses the short lines too', () {
      expect(
        OjoDialogue.minimalLines[ReminderKind.water],
        contains(
          say(ReminderKind.water, day, NudgeTone.minimal, welcomeBack: true),
        ),
      );
    });

    test('a custom reminder still says its title in every tone', () {
      for (final tone in NudgeTone.values) {
        final b = dialogue.bubbleFor(
          nudge(ReminderKind.custom, title: 'Call mom'),
          day,
          corner,
          tone: tone,
        );
        expect(b.text, 'Call mom');
      }
    });

    test('the minimal pool has 2-3 non-empty lines per type', () {
      for (final kind in lineKinds) {
        final lines = OjoDialogue.minimalLines[kind]!;
        expect(lines.length, inInclusiveRange(2, 3));
        expect(lines.every((l) => l.trim().isNotEmpty), isTrue);
      }
    });
  });

  group("the user's pose (task A, D28)", () {
    String pose(OjoNudge n, DateTime when, String? pick) =>
        dialogue.bubbleFor(n, when, corner, pose: pick).pose;

    test('by day the picked pose wins', () {
      expect(pose(nudge(ReminderKind.water), day, 'idle'), 'idle');
    });

    test('by day it wins for welcome back and bedtime too', () {
      expect(
        pose(nudge(ReminderKind.water, welcomeBack: true), day, 'idle'),
        'idle',
      );
      expect(pose(nudge(ReminderKind.bedtime), day, 'happy'), 'happy');
    });

    test('at night OJO is always sleepy, whatever was picked', () {
      expect(pose(nudge(ReminderKind.water), night, 'happy'), 'sleepy');
    });

    test('with no pick the pose table applies', () {
      expect(pose(nudge(ReminderKind.water), day, null), 'talk');
    });
  });

  group('what OJO holds (D35)', () {
    String? prop(OjoNudge n, DateTime when, {String? pick}) =>
        dialogue.bubbleFor(n, when, corner, pose: pick).prop;

    test('water holds the cup, screen time the phone, the rest nothing', () {
      expect(prop(nudge(ReminderKind.water), day), 'cup');
      expect(prop(nudge(ReminderKind.screenTime), day), 'phone');
      for (final kind in [
        ReminderKind.stretch,
        ReminderKind.bedtime,
        ReminderKind.custom,
      ]) {
        expect(prop(nudge(kind), day), isNull, reason: kind.name);
      }
    });

    test(
      'the prop stays at night, for welcome back and with a picked pose',
      () {
        expect(prop(nudge(ReminderKind.water), night), 'cup');
        expect(prop(nudge(ReminderKind.water, welcomeBack: true), day), 'cup');
        expect(
          prop(nudge(ReminderKind.screenTime), day, pick: 'idle'),
          'phone',
        );
      },
    );

    test('every prop is one the overlay knows', () {
      for (final kind in [...lineKinds, ReminderKind.custom]) {
        expect([null, 'cup', 'phone'], contains(prop(nudge(kind), day)));
      }
    });
  });

  group('the retry after an ignored bubble says "no rush" (D34)', () {
    String line(OjoNudge n, DateTime when, {NudgeTone? tone}) => dialogue
        .bubbleFor(
          n,
          when,
          corner,
          tone: tone ?? NudgeTone.cheerful,
          retry: true,
        )
        .text;

    for (final kind in lineKinds) {
      test('${kind.name} uses its retry lines, by day and at night', () {
        expect(OjoDialogue.retryLines[kind], contains(line(nudge(kind), day)));
        expect(
          OjoDialogue.retryLines[kind],
          contains(line(nudge(kind), night)),
        );
      });
    }

    test("the retry keeps the pose and does not mix in the user's line", () {
      final n = nudge(ReminderKind.water, message: 'Had some water lately?');
      final seen = {for (var i = 0; i < 30; i++) line(n, day)};
      expect(seen, OjoDialogue.retryLines[ReminderKind.water]!.toSet());
      expect(
        dialogue.bubbleFor(n, day, corner, retry: true).pose,
        dialogue.bubbleFor(n, day, corner).pose,
      );
    });

    test('minimal stays minimal on the retry', () {
      expect(
        OjoDialogue.minimalLines[ReminderKind.water],
        contains(line(nudge(ReminderKind.water), day, tone: NudgeTone.minimal)),
      );
    });

    test('a custom reminder still says its own line', () {
      expect(
        line(nudge(ReminderKind.custom, message: 'Feed Mingming!'), day),
        'Feed Mingming!',
      );
    });
  });

  group('every line fits the bubble, about 2 lines (D36)', () {
    test('no line is longer than 40 characters', () {
      for (final pools in [
        OjoDialogue.dayLines,
        OjoDialogue.nightLines,
        OjoDialogue.welcomeBackLines,
        OjoDialogue.retryLines,
        OjoDialogue.minimalLines,
      ]) {
        for (final line in pools.values.expand((l) => l)) {
          expect(line.runes.length, lessThanOrEqualTo(40), reason: line);
        }
      }
    });

    test('water and screen time each have a line about the cup or phone', () {
      bool mentions(ReminderKind k, String word) =>
          OjoDialogue.dayLines[k]!.any((l) => l.toLowerCase().contains(word));
      expect(mentions(ReminderKind.water, 'cup'), isTrue);
      expect(mentions(ReminderKind.screenTime, 'phone'), isTrue);
    });
  });

  group("the user's line, \"What OJO says\" (task D, D32)", () {
    const mine = 'Had some water lately?';

    /// Every line OJO picks for [n] in [count] bubbles in a row.
    Set<String> linesSeen(
      OjoNudge n,
      DateTime when, {
      NudgeTone tone = NudgeTone.cheerful,
      int count = 200, // pools hold up to 12 lines (D40)
    }) => {
      for (var i = 0; i < count; i++)
        dialogue.bubbleFor(n, when, corner, tone: tone).text,
    };

    test('by day in cheerful it rotates in with the day lines', () {
      final seen = linesSeen(nudge(ReminderKind.water, message: mine), day);
      expect(seen, {...OjoDialogue.dayLines[ReminderKind.water]!, mine});
    });

    test('by day in chill it rotates in with the calm lines', () {
      final seen = linesSeen(
        nudge(ReminderKind.water, message: mine),
        day,
        tone: NudgeTone.chill,
      );
      expect(seen, {...OjoDialogue.nightLines[ReminderKind.water]!, mine});
    });

    test('it is never shown twice in a row (D2)', () {
      final n = nudge(ReminderKind.water, message: mine);
      var last = '';
      for (var i = 0; i < 40; i++) {
        final text = dialogue.bubbleFor(n, day, corner).text;
        expect(text, isNot(last));
        last = text;
      }
    });

    test('at night, for welcome back and in minimal, only OJO speaks', () {
      final n = nudge(ReminderKind.water, message: mine);
      expect(linesSeen(n, night), isNot(contains(mine)), reason: 'night');
      expect(
        linesSeen(
          nudge(ReminderKind.water, message: mine, welcomeBack: true),
          day,
        ),
        isNot(contains(mine)),
        reason: 'welcome back',
      );
      expect(
        linesSeen(n, day, tone: NudgeTone.minimal),
        isNot(contains(mine)),
        reason: 'minimal',
      );
    });

    test('a blank line adds nothing to the pool', () {
      final seen = linesSeen(nudge(ReminderKind.water, message: '  '), day);
      expect(seen, OjoDialogue.dayLines[ReminderKind.water]!.toSet());
    });

    test('a custom reminder says its line, or its title when blank', () {
      expect(
        dialogue
            .bubbleFor(
              nudge(
                ReminderKind.custom,
                title: 'Cat',
                message: 'Feed Mingming!',
              ),
              night,
              corner,
              tone: NudgeTone.minimal,
            )
            .text,
        'Feed Mingming!',
      );
      expect(
        dialogue
            .bubbleFor(nudge(ReminderKind.custom, title: 'Cat'), day, corner)
            .text,
        'Cat',
      );
    });
  });

  group("a chat's bubble (spec 014 AC6)", () {
    const movie = OjoChat(
      kind: ChatKind.movie,
      text: 'May the focus be with you.',
    );
    const joke = OjoChat(
      kind: ChatKind.joke,
      text: 'Why was the math book sad?',
      punchline: 'Too many problems.',
    );
    OjoNudge chatNudge(OjoChat chat) => OjoNudge(
      reminderId: 0,
      kind: ReminderKind.custom,
      title: chat.text,
      chat: chat,
    );

    test('is chatBubble, whatever the tone, pose, hour or retry', () {
      for (final chat in [movie, joke]) {
        final bubble = dialogue.bubbleFor(
          chatNudge(chat),
          night,
          corner,
          tone: NudgeTone.minimal,
          pose: 'idle',
          retry: true,
        );
        expect(bubble, chatBubble(chat, corner));
      }
    });

    test('a joke keeps its reveal and a movie line its star', () {
      expect(
        dialogue.bubbleFor(chatNudge(joke), day, corner).reveal,
        joke.punchline,
      );
      expect(dialogue.bubbleFor(chatNudge(movie), day, corner).emote, 'star');
    });
  });

  group('the stage (spec 015)', () {
    const movie = OjoChat(
      kind: ChatKind.movie,
      text: 'May the focus be with you.',
    );
    const joke = OjoChat(
      kind: ChatKind.joke,
      text: 'Why was the math book sad?',
      punchline: 'Too many problems.',
    );
    OjoNudge chatNudge(OjoChat chat) => OjoNudge(
      reminderId: 0,
      kind: ReminderKind.custom,
      title: chat.text,
      chat: chat,
    );

    Set<String?> stages(
      OjoDialogue d,
      OjoNudge n,
      DateTime t, {
      bool retry = false,
    }) => {
      for (var i = 0; i < 300; i++)
        d.bubbleFor(n, t, corner, spots: SpotsMode.mix, retry: retry).stage,
    };

    test(
      'corner-only mode (the default) leaves the stage unset (old look)',
      () {
        final b = dialogue.bubbleFor(nudge(ReminderKind.water), day, corner);
        expect(b.stage, isNull);
        expect(dialogue.bubbleFor(chatNudge(movie), day, corner).stage, isNull);
      },
    );

    test('mix: a day reminder uses the spots, never a walk-by', () {
      final s = stages(OjoDialogue(Random(2)), nudge(ReminderKind.water), day);
      expect(s, {'corner', 'edge', 'top', 'bottom', 'sneak'});
    });

    test('mix: retry, welcome back and night reminders stay in the corner', () {
      final d = OjoDialogue(Random(3));
      expect(stages(d, nudge(ReminderKind.water), day, retry: true), {
        'corner',
      });
      expect(stages(d, nudge(ReminderKind.water, welcomeBack: true), day), {
        'corner',
      });
      expect(stages(d, nudge(ReminderKind.water), night), {'corner'});
    });

    test('mix: a joke with a punchline never walks; a plain chat can', () {
      final d = OjoDialogue(Random(4));
      final jokes = stages(d, chatNudge(joke), day);
      expect(jokes, isNot(contains('walk')));
      expect(jokes, isNot(contains('run')));
      expect(jokes, isNot(contains('trip')));
      expect(stages(d, chatNudge(movie), day), contains('walk'));
    });

    test('a staged chat is still chatBubble plus the stage', () {
      final b = OjoDialogue(
        Random(5),
      ).bubbleFor(chatNudge(movie), day, corner, spots: SpotsMode.mix);
      expect(b, chatBubble(movie, corner).copyWith(stage: b.stage));
    });
  });
}

void lyingDownTests() {
  group('lying down (spec 016, D45)', () {
    late OjoDialogue dialogue;
    setUp(() => dialogue = OjoDialogue(Random(1)));

    String say(OjoNudge n, {NudgeTone tone = NudgeTone.cheerful}) =>
        dialogue.bubbleFor(n, day, corner, tone: tone, lyingDown: true).text;

    test('stretch uses the lying-down lines, never the posture ones', () {
      for (var i = 0; i < 20; i++) {
        expect(
          OjoDialogue.lyingLines[ReminderKind.stretch],
          contains(say(nudge(ReminderKind.stretch))),
        );
      }
    });

    test('a stretch welcome back while lying down too', () {
      expect(
        OjoDialogue.lyingLines[ReminderKind.stretch],
        contains(say(nudge(ReminderKind.stretch, welcomeBack: true))),
      );
    });

    test('water is not changed', () {
      expect(
        OjoDialogue.dayLines[ReminderKind.water],
        contains(say(nudge(ReminderKind.water))),
      );
    });

    test('minimal stays minimal', () {
      expect(
        OjoDialogue.minimalLines[ReminderKind.stretch],
        contains(say(nudge(ReminderKind.stretch), tone: NudgeTone.minimal)),
      );
    });

    test('lying-down lines fit the bubble', () {
      for (final line in OjoDialogue.lyingLines.values.expand((l) => l)) {
        expect(line.length, lessThanOrEqualTo(40), reason: line);
      }
      expect(OjoDialogue.lyingLines[ReminderKind.stretch], hasLength(5));
    });
  });
}
