import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/models/deferred_nudge.dart';
import 'package:wijit/data/models/reminder.dart';
import 'package:wijit/domain/clock.dart';
import 'package:wijit/domain/ojo_chat.dart';
import 'package:wijit/domain/ojo_state_machine.dart';
import 'package:wijit/platform/overlay_event.dart';

final start = DateTime(2026, 12, 7, 10);
final water = OjoNudge(reminderId: 1, kind: ReminderKind.water, title: 'Water');
final screen = OjoNudge(
  reminderId: 4,
  kind: ReminderKind.screenTime,
  title: 'Screen break',
);

final stretch = OjoNudge(
  reminderId: 2,
  kind: ReminderKind.stretch,
  title: 'Stretch',
);
final bedtime = OjoNudge(
  reminderId: 3,
  kind: ReminderKind.bedtime,
  title: 'Bedtime',
);
final custom = OjoNudge(
  reminderId: 9,
  kind: ReminderKind.custom,
  title: 'Feed the cat',
);

late FakeClock clock;
late OjoStateMachine ojo;

/// Puts [n] on screen: due, allowed, overlay shown.
void showBubble(OjoNudge n) {
  ojo.nudgeDue(n, null);
  ojo.overlayShown();
}

void main() {
  setUp(() {
    clock = FakeClock(start);
    ojo = OjoStateMachine(clock: clock, retractSeconds: 10, snoozeMinutes: 15);
  });

  group('peeking (US2 scenario 1)', () {
    test('starts idle', () {
      expect(ojo.state, OjoState.idle);
    });

    test('a due nudge the policy allows asks for a bubble and is peeking', () {
      final effects = ojo.nudgeDue(water, null);

      expect(ojo.state, OjoState.peeking);
      expect(effects, [
        isA<ShowBubble>().having((e) => e.nudge, 'nudge', water),
      ]);
    });

    test('once the overlay shows the bubble, OJO awaits a response', () {
      ojo.nudgeDue(water, null);

      final effects = ojo.overlayShown();

      expect(ojo.state, OjoState.awaitingResponse);
      expect(effects, isEmpty);
    });
  });

  group('busy phone (US2 scenario 2, FR-013)', () {
    test('a held nudge is reported with its reason and OJO stays idle', () {
      final effects = ojo.nudgeDue(water, SuppressionReason.game);

      expect(ojo.state, OjoState.idle);
      expect(effects, [
        isA<HoldNudge>()
            .having((e) => e.nudge, 'nudge', water)
            .having((e) => e.reason, 'reason', SuppressionReason.game)
            .having((e) => e.cause, 'cause', HoldCause.busyPhone),
      ]);
    });

    test('a screen-time nudge is dropped, never held (D7)', () {
      final effects = ojo.nudgeDue(screen, SuppressionReason.call);

      expect(ojo.state, OjoState.idle);
      expect(effects, [
        isA<DropNudge>().having((e) => e.nudge, 'nudge', screen),
      ]);
    });
  });

  group('tapping the button (US2 scenarios 3-4, D13)', () {
    for (final n in [water, stretch, custom]) {
      test('${n.kind.name}: a tap means acted, then idle', () {
        showBubble(n);

        final effects = ojo.overlayEvent(OverlayEvent.actionTapped);

        expect(ojo.state, OjoState.idle);
        expect(effects, [isA<NudgeActed>().having((e) => e.nudge, 'nudge', n)]);
      });
    }

    for (final n in [bedtime, screen]) {
      test('${n.kind.name}: a tap on "In a bit" snoozes it', () {
        showBubble(n);

        final effects = ojo.overlayEvent(OverlayEvent.actionTapped);

        expect(ojo.state, OjoState.snoozed);
        expect(effects, [
          isA<NudgeSnoozed>()
              .having((e) => e.nudge, 'nudge', n)
              .having(
                (e) => e.until,
                'until',
                start.add(const Duration(minutes: 15)),
              ),
        ]);
      });
    }
  });

  group('ignored bubbles and snoozes (US2 scenarios 5-7, D14)', () {
    const snooze = Duration(minutes: 15);

    test('the first ignore snoozes the nudge for one retry', () {
      showBubble(water);

      final effects = ojo.overlayEvent(OverlayEvent.retracted);

      expect(ojo.state, OjoState.snoozed);
      expect(effects, [
        isA<NudgeSnoozed>().having((e) => e.until, 'until', start.add(snooze)),
      ]);
    });

    test('before the snooze time a check does nothing', () {
      showBubble(water);
      ojo.overlayEvent(OverlayEvent.retracted);
      clock.advance(snooze - const Duration(seconds: 1));

      expect(ojo.check(null), isEmpty);
      expect(ojo.state, OjoState.snoozed);
    });

    test('after the snooze time, a check while free peeks again', () {
      showBubble(water);
      ojo.overlayEvent(OverlayEvent.retracted);
      clock.advance(snooze);

      final effects = ojo.check(null);

      expect(ojo.state, OjoState.peeking);
      expect(effects, [
        isA<ShowBubble>().having((e) => e.nudge, 'nudge', water),
      ]);
    });

    test(
      'the first peek is not a retry; the peek after an ignore is (D34)',
      () {
        expect(ojo.nudgeDue(water, null), [
          isA<ShowBubble>().having((e) => e.retry, 'retry', isFalse),
        ]);
        ojo.overlayShown();
        ojo.overlayEvent(OverlayEvent.retracted);
        clock.advance(snooze);

        expect(ojo.check(null), [
          isA<ShowBubble>().having((e) => e.retry, 'retry', isTrue),
        ]);
      },
    );

    test('the peek after an "In a bit" tap is not a retry (D34)', () {
      showBubble(bedtime);
      ojo.overlayEvent(OverlayEvent.actionTapped);
      clock.advance(snooze);

      expect(ojo.check(null), [
        isA<ShowBubble>().having((e) => e.retry, 'retry', isFalse),
      ]);
    });

    test('a second ignore gives up: retracted, then idle', () {
      showBubble(water);
      ojo.overlayEvent(OverlayEvent.retracted);
      clock.advance(snooze);
      ojo.check(null);
      ojo.overlayShown();

      final effects = ojo.overlayEvent(OverlayEvent.retracted);

      expect(ojo.state, OjoState.idle);
      expect(effects, [
        isA<NudgeRetracted>().having((e) => e.nudge, 'nudge', water),
      ]);
    });

    test(
      'a nudge tapped "In a bit" still gets its one retry when ignored later',
      () {
        showBubble(bedtime);
        ojo.overlayEvent(OverlayEvent.actionTapped); // snoozed by the tap
        clock.advance(snooze);
        ojo.check(null);
        ojo.overlayShown();

        final effects = ojo.overlayEvent(OverlayEvent.retracted);

        expect(ojo.state, OjoState.snoozed);
        expect(effects, [isA<NudgeSnoozed>()]);
      },
    );

    test('the retry count starts fresh for the next nudge', () {
      showBubble(water);
      ojo.overlayEvent(OverlayEvent.retracted);
      clock.advance(snooze);
      ojo.check(null);
      ojo.overlayShown();
      ojo.overlayEvent(OverlayEvent.retracted); // gave up on water

      showBubble(stretch);
      final effects = ojo.overlayEvent(OverlayEvent.retracted);

      expect(effects, [isA<NudgeSnoozed>()]);
    });
  });

  group('busy after a snooze, and overlay failures (US2 scenarios 7-8)', () {
    test('still busy when the snooze ends: the nudge is held', () {
      showBubble(water);
      ojo.overlayEvent(OverlayEvent.retracted);
      clock.advance(const Duration(minutes: 15));

      final effects = ojo.check(SuppressionReason.game);

      expect(ojo.state, OjoState.idle);
      expect(effects, [
        isA<HoldNudge>()
            .having((e) => e.nudge, 'nudge', water)
            .having((e) => e.reason, 'reason', SuppressionReason.game)
            .having((e) => e.cause, 'cause', HoldCause.busyPhone),
      ]);
    });

    test('the overlay cannot show the bubble: the nudge is held (D16)', () {
      ojo.nudgeDue(water, null);

      final effects = ojo.overlayFailed();

      expect(ojo.state, OjoState.idle);
      expect(effects, [
        isA<HoldNudge>()
            .having((e) => e.reason, 'reason', isNull)
            .having((e) => e.cause, 'cause', HoldCause.overlayUnavailable),
      ]);
    });
  });

  group('a bubble can never get stuck (FR-011, SC-003)', () {
    test(
      'no event within retract time + 5 s: a check treats it as ignored',
      () {
        showBubble(water);
        clock.advance(const Duration(seconds: 15)); // retractSeconds 10 + 5

        final effects = ojo.check(null);

        expect(ojo.state, OjoState.snoozed);
        expect(effects, [isA<NudgeSnoozed>()]);
      },
    );

    test('before retract time + 5 s a check leaves the bubble alone', () {
      showBubble(water);
      clock.advance(const Duration(seconds: 14));

      expect(ojo.check(null), isEmpty);
      expect(ojo.state, OjoState.awaitingResponse);
    });

    test('a late retract after the safety timeout is ignored', () {
      showBubble(water);
      clock.advance(const Duration(seconds: 15));
      ojo.check(null); // timed out -> snoozed

      expect(ojo.overlayEvent(OverlayEvent.retracted), isEmpty);
      expect(ojo.state, OjoState.snoozed);
    });
  });

  group('stray inputs are ignored', () {
    test('a tap or retract while idle does nothing', () {
      expect(ojo.overlayEvent(OverlayEvent.actionTapped), isEmpty);
      expect(ojo.overlayEvent(OverlayEvent.retracted), isEmpty);
      expect(ojo.state, OjoState.idle);
    });

    test('a duplicate tap after acting does nothing', () {
      showBubble(water);
      ojo.overlayEvent(OverlayEvent.actionTapped);

      expect(ojo.overlayEvent(OverlayEvent.actionTapped), isEmpty);
      expect(ojo.state, OjoState.idle);
    });

    test('overlay shown or failed while not peeking does nothing', () {
      expect(ojo.overlayShown(), isEmpty);
      expect(ojo.overlayFailed(), isEmpty);
      expect(ojo.state, OjoState.idle);
    });

    test('a check while idle does nothing', () {
      expect(ojo.check(null), isEmpty);
      expect(ojo.state, OjoState.idle);
    });
  });

  group('a nudge due while OJO is busy (FR-019, D17)', () {
    final water2 = OjoNudge(
      reminderId: 1,
      kind: ReminderKind.water,
      title: 'Water',
    );
    final otherCustom = OjoNudge(
      reminderId: 10,
      kind: ReminderKind.custom,
      title: 'Call mom',
    );

    final busyWays = <String, void Function()>{
      'peeking': () => ojo.nudgeDue(water, null),
      'awaiting a response': () => showBubble(water),
      'snoozed': () {
        showBubble(water);
        ojo.overlayEvent(OverlayEvent.retracted);
      },
    };

    busyWays.forEach((name, makeBusy) {
      test('while $name, the same kind is dropped', () {
        makeBusy();
        final before = ojo.state;

        final effects = ojo.nudgeDue(water2, null);

        expect(effects, [
          isA<DropNudge>().having((e) => e.nudge, 'nudge', water2),
        ]);
        expect(ojo.state, before, reason: 'the current nudge is unaffected');
      });

      test('while $name, a different kind is held (cause ojoBusy)', () {
        makeBusy();
        final before = ojo.state;

        final effects = ojo.nudgeDue(stretch, null);

        expect(effects, [
          isA<HoldNudge>()
              .having((e) => e.nudge, 'nudge', stretch)
              .having((e) => e.cause, 'cause', HoldCause.ojoBusy),
        ]);
        expect(ojo.state, before, reason: 'the current nudge is unaffected');
      });
    });

    test('two different custom reminders count as different (research R5)', () {
      showBubble(custom);

      final effects = ojo.nudgeDue(otherCustom, null);

      expect(effects, [
        isA<HoldNudge>().having((e) => e.cause, 'cause', HoldCause.ojoBusy),
      ]);
    });

    test('the same custom reminder again is dropped', () {
      showBubble(custom);

      expect(ojo.nudgeDue(custom, null), [isA<DropNudge>()]);
    });

    test('the current bubble still works after a held newcomer', () {
      showBubble(water);
      ojo.nudgeDue(stretch, null);

      final effects = ojo.overlayEvent(OverlayEvent.actionTapped);

      expect(effects, [
        isA<NudgeActed>().having((e) => e.nudge, 'nudge', water),
      ]);
    });

    test(
      'a screen-time nudge is dropped, never held, even while busy (D7)',
      () {
        showBubble(water);

        expect(ojo.nudgeDue(screen, null), [isA<DropNudge>()]);
      },
    );
  });

  group('screen-time sessions (task B, D30)', () {
    void snooze(OjoNudge n) {
      showBubble(n);
      ojo.overlayEvent(OverlayEvent.actionTapped); // "In a bit"
    }

    test('busy when its snooze ends: it stays snoozed, no queue', () {
      snooze(screen);
      clock.advance(const Duration(minutes: 15));

      expect(ojo.check(SuppressionReason.game), isEmpty);
      expect(ojo.state, OjoState.snoozed);

      expect(ojo.check(null), [
        isA<ShowBubble>().having((e) => e.nudge, 'nudge', screen),
      ]);
    });

    test('the session ends: a snoozed screen-time nudge is forgotten', () {
      snooze(screen);

      expect(ojo.endScreenSession(), [
        isA<DropNudge>().having((e) => e.nudge, 'nudge', screen),
      ]);
      expect(ojo.state, OjoState.idle);
      expect(ojo.current, isNull);
    });

    test('the session ending leaves other snoozed nudges alone', () {
      snooze(bedtime);
      expect(ojo.endScreenSession(), isEmpty);
      expect(ojo.state, OjoState.snoozed);
    });

    test('the session ending does nothing while a bubble is up', () {
      showBubble(screen);
      expect(ojo.endScreenSession(), isEmpty);
      expect(ojo.state, OjoState.awaitingResponse);
    });
  });

  group('a chat is never retried, snoozed, held or queued (spec 014 AC1)', () {
    const joke = OjoChat(
      kind: ChatKind.joke,
      text: 'Why did the phone wear glasses?',
      punchline: 'It lost its contacts!',
    );
    final chat = OjoNudge(
      reminderId: 0,
      kind: ReminderKind.custom,
      title: joke.text,
      chat: joke,
    );
    final screenChat = OjoNudge(
      reminderId: 0,
      kind: ReminderKind.screenTime,
      title: 'fact',
      chat: const OjoChat(kind: ChatKind.screenStat, text: '1h on screen'),
    );

    test('a nudge has no chat by default', () {
      expect(water.chat, isNull);
    });

    test('on a free phone it peeks like a nudge', () {
      expect(ojo.nudgeDue(chat, null), [
        isA<ShowBubble>().having((e) => e.nudge.chat, 'chat', joke),
      ]);
      expect(ojo.state, OjoState.peeking);
    });

    test('ignored: retracted and idle, no retry', () {
      showBubble(chat);
      expect(ojo.overlayEvent(OverlayEvent.retracted), [
        isA<NudgeRetracted>().having((e) => e.nudge, 'nudge', chat),
      ]);
      expect(ojo.state, OjoState.idle);
      expect(ojo.current, isNull);
    });

    test('never reported back: retracted at the safety timeout', () {
      showBubble(chat);
      clock.advance(const Duration(seconds: 15));
      expect(ojo.check(null), [isA<NudgeRetracted>()]);
      expect(ojo.state, OjoState.idle);
      clock.advance(const Duration(minutes: 30));
      expect(ojo.check(null), isEmpty, reason: 'never comes back');
    });

    test('a tap is acted and idle, whatever the kind', () {
      for (final n in [chat, screenChat]) {
        showBubble(n);
        expect(ojo.overlayEvent(OverlayEvent.actionTapped), [
          isA<NudgeActed>().having((e) => e.nudge, 'nudge', n),
        ]);
        expect(ojo.state, OjoState.idle);
        expect(ojo.current, isNull);
      }
    });

    test('the phone is busy: dropped, not held', () {
      expect(ojo.nudgeDue(chat, SuppressionReason.game), [
        isA<DropNudge>().having((e) => e.nudge, 'nudge', chat),
      ]);
      expect(ojo.state, OjoState.idle);
    });

    test('OJO is busy: dropped, not held', () {
      showBubble(water);
      expect(ojo.nudgeDue(chat, null), [
        isA<DropNudge>().having((e) => e.nudge, 'nudge', chat),
      ]);
      expect(ojo.current, water);
    });

    test('the overlay fails: dropped, not held', () {
      ojo.nudgeDue(chat, null);
      expect(ojo.overlayFailed(), [
        isA<DropNudge>().having((e) => e.nudge, 'nudge', chat),
      ]);
      expect(ojo.state, OjoState.idle);
      expect(ojo.current, isNull);
    });

    test('a reminder due while a chat is up waits in line as before', () {
      showBubble(chat);
      expect(ojo.nudgeDue(water, null), [
        isA<HoldNudge>().having((e) => e.cause, 'cause', HoldCause.ojoBusy),
      ]);
    });
  });

  group('a heads-up cuts in while OJO waits on a snooze (D48)', () {
    final headsUp = OjoNudge(
      reminderId: 0,
      kind: ReminderKind.custom,
      title: 'Losartan in 1 h',
      chat: const OjoChat(kind: ChatKind.headsUp, text: 'Losartan in 1 h 💊'),
    );

    /// Water was ignored once: snoozed for 15 minutes, nothing on screen.
    void snoozeWater() {
      showBubble(water);
      ojo.overlayEvent(OverlayEvent.retracted);
      expect(ojo.state, OjoState.snoozed);
    }

    test('while snoozed it shows at once; water is set aside', () {
      snoozeWater();
      expect(ojo.cutIn(headsUp), [
        isA<ShowBubble>().having((e) => e.nudge, 'nudge', headsUp),
      ]);
      expect(ojo.state, OjoState.peeking);
      expect(ojo.current, headsUp);
    });

    test('when it ends, water is snoozed again with the same time left', () {
      snoozeWater();
      ojo.cutIn(headsUp);
      ojo.overlayShown();
      clock.advance(const Duration(minutes: 1));
      expect(ojo.overlayEvent(OverlayEvent.actionTapped), [
        isA<NudgeActed>().having((e) => e.nudge, 'nudge', headsUp),
      ]);
      expect(ojo.state, OjoState.snoozed);
      expect(ojo.current, water);
      clock.advance(const Duration(minutes: 13));
      expect(ojo.check(null), isEmpty);
      clock.advance(const Duration(minutes: 1)); // 15 min after the snooze
      expect(ojo.check(null), [
        isA<ShowBubble>()
            .having((e) => e.nudge, 'nudge', water)
            .having((e) => e.retry, 'retry', isTrue),
      ]);
    });

    test('water keeps its one retry: ignored again, it is retracted', () {
      snoozeWater();
      ojo.cutIn(headsUp);
      ojo.overlayShown();
      ojo.overlayEvent(OverlayEvent.retracted);
      clock.advance(const Duration(minutes: 15));
      ojo.check(null);
      ojo.overlayShown();
      expect(ojo.overlayEvent(OverlayEvent.retracted), [
        isA<NudgeRetracted>().having((e) => e.nudge, 'nudge', water),
      ]);
      expect(ojo.state, OjoState.idle);
    });

    test('the overlay fails: water is still snoozed', () {
      snoozeWater();
      ojo.cutIn(headsUp);
      ojo.overlayFailed();
      expect(ojo.state, OjoState.snoozed);
      expect(ojo.current, water);
    });

    test('not while a bubble is up, idle, or for a reminder', () {
      expect(ojo.cutIn(headsUp), isEmpty); // idle: use nudgeDue
      showBubble(water);
      expect(ojo.cutIn(headsUp), isEmpty); // on screen
      ojo.overlayEvent(OverlayEvent.retracted);
      expect(ojo.cutIn(stretch), isEmpty); // not a chat
      expect(ojo.current, water);
    });
  });
}
