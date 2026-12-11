import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/models/reminder.dart';
import 'package:wijit/domain/ojo_chat.dart';
import 'package:wijit/domain/ojo_chat_lines.dart';
import 'package:wijit/platform/overlay_request.dart';

import 'test_reminders.dart';

/// A Random that always says 0: the first category, the first free line, and
/// a screen fact whenever one is eligible.
class ZeroRandom implements Random {
  @override
  int nextInt(int max) => 0;
  @override
  double nextDouble() => 0;
  @override
  bool nextBool() => false;
}

const pools = {
  ChatKind.wellbeing: wellbeingLines,
  ChatKind.motivation: motivationLines,
  ChatKind.joke: jokeLines,
  ChatKind.oneLiner: oneLinerLines,
  ChatKind.movie: movieLines,
};

/// Picks [n] chats at [time], counting each kind.
Map<ChatKind, int> kindCounts(DateTime time, {bool anyTime = false}) {
  final picker = ChatPicker(Random(7));
  final counts = <ChatKind, int>{};
  for (var i = 0; i < 2000; i++) {
    final chat = picker.pick(time, anyTime: anyTime)!;
    counts[chat.kind] = (counts[chat.kind] ?? 0) + 1;
  }
  return counts;
}

/// Each kind's share is within 5 points of its weight (2000 picks).
void expectWeights(Map<ChatKind, int> counts, Map<ChatKind, int> weights) {
  weights.forEach((kind, weight) {
    expect(
      counts[kind] ?? 0,
      inInclusiveRange(20 * (weight - 5), 20 * (weight + 5)),
      reason: '${kind.name} should be about $weight %',
    );
  });
}

void main() {
  recapTests();
  seasonAndNameTests();
  group('formatDuration (AC5)', () {
    test('45m, 1h, 1h 20m', () {
      expect(formatDuration(const Duration(minutes: 45)), '45m');
      expect(formatDuration(const Duration(hours: 1)), '1h');
      expect(formatDuration(const Duration(minutes: 80)), '1h 20m');
    });
  });

  group('no chats at night (AC3)', () {
    test('null from 22:00 to 06:59', () {
      final picker = ChatPicker(Random(1));
      expect(picker.pick(at(22)), isNull);
      expect(picker.pick(at(2)), isNull);
      expect(picker.pick(at(6, 59)), isNull);
    });

    test('a chat from 07:00 to 21:59', () {
      final picker = ChatPicker(Random(1));
      expect(picker.pick(at(7)), isNotNull);
      expect(picker.pick(at(21, 59)), isNotNull);
    });

    test('anyTime chats at night too ("Try a chat")', () {
      expect(ChatPicker(Random(1)).pick(at(23), anyTime: true), isNotNull);
    });
  });

  group('category weights by the hour (AC4)', () {
    test('07:00-11:59', () {
      expectWeights(kindCounts(at(9)), {
        ChatKind.wellbeing: 25,
        ChatKind.motivation: 40,
        ChatKind.joke: 15,
        ChatKind.oneLiner: 5,
        ChatKind.movie: 15,
      });
    });

    test('12:00-17:59', () {
      expectWeights(kindCounts(at(14)), {
        ChatKind.wellbeing: 20,
        ChatKind.motivation: 15,
        ChatKind.joke: 30,
        ChatKind.oneLiner: 15,
        ChatKind.movie: 20,
      });
    });

    const evening = {
      ChatKind.wellbeing: 40,
      ChatKind.motivation: 10,
      ChatKind.joke: 20,
      ChatKind.oneLiner: 10,
      ChatKind.movie: 20,
    };

    test('18:00-21:59', () => expectWeights(kindCounts(at(19)), evening));

    test('anyTime at night uses the evening weights', () {
      expectWeights(kindCounts(at(23), anyTime: true), evening);
    });

    test('no screen facts without screen facts', () {
      expect(kindCounts(at(9)).containsKey(ChatKind.screenStat), isFalse);
    });
  });

  group('variety (AC4)', () {
    test(
      'a line comes back only after 20 other chats, or its pool ran out',
      () {
        final picker = ChatPicker(Random(3));
        final picks = [for (var i = 0; i < 1500; i++) picker.pick(at(14))!];
        for (var i = 0; i < picks.length; i++) {
          final window = picks.sublist(max(0, i - 20), i);
          if (!window.contains(picks[i])) continue;
          final pool = pools[picks[i].kind]!;
          final shown = {for (final c in window) c.text};
          expect(
            pool.every((l) => shown.contains(l.text)),
            isTrue,
            reason: '${picks[i]} repeated at $i while its pool had fresh lines',
          );
        }
      },
    );

    test('when the pool runs out, the oldest line comes back', () {
      final picker = ChatPicker(ZeroRandom());
      final picks = [
        for (var i = 0; i <= wellbeingLines.length; i++) picker.pick(at(9))!,
      ];
      expect(picks.every((c) => c.kind == ChatKind.wellbeing), isTrue);
      expect(
        picks.take(wellbeingLines.length).map((c) => c.text).toSet(),
        hasLength(wellbeingLines.length),
        reason: 'every line once first',
      );
      expect(picks.last.text, picks.first.text);
    });

    test('a joke carries its punchline', () {
      final picker = ChatPicker(Random(5));
      final joke = [
        for (var i = 0; i < 100; i++) picker.pick(at(14))!,
      ].firstWhere((c) => c.kind == ChatKind.joke);
      final line = jokeLines.firstWhere((l) => l.text == joke.text);
      expect(joke.punchline, line.punchline);
    });
  });

  group('screen-time facts (AC5)', () {
    final now = at(10);
    DateTime minutesAgo(int m) => now.subtract(Duration(minutes: m));

    test('unbroken use of 60 min or more: a streak fact', () {
      final chat = ChatPicker(
        ZeroRandom(),
      ).pick(now, screenOnSince: minutesAgo(80))!;
      expect(chat.kind, ChatKind.screenStat);
      expect(chat.text, screenStreakLines.first.replaceAll('{t}', '1h 20m'));
      expect(chat.punchline, isNull);
    });

    test("3 h or more today: a today fact", () {
      final chat = ChatPicker(ZeroRandom()).pick(
        now,
        screenOnSince: minutesAgo(10),
        screenOnToday: const Duration(hours: 3, minutes: 10),
      )!;
      expect(chat.kind, ChatKind.screenStat);
      expect(chat.text, screenTodayLines.first.replaceAll('{t}', '3h 10m'));
    });

    test("unbroken use wins over today's total", () {
      final chat = ChatPicker(ZeroRandom()).pick(
        now,
        screenOnSince: minutesAgo(60),
        screenOnToday: const Duration(hours: 4),
      )!;
      expect(chat.text, screenStreakLines.first.replaceAll('{t}', '1h'));
    });

    test('under 60 min unbroken and under 3 h today: no fact', () {
      final chat = ChatPicker(ZeroRandom()).pick(
        now,
        screenOnSince: minutesAgo(59),
        screenOnToday: const Duration(hours: 2, minutes: 59),
      )!;
      expect(chat.kind, isNot(ChatKind.screenStat));
    });

    test('no fact within 90 min of the last one', () {
      final picker = ChatPicker(ZeroRandom());
      const today = Duration(hours: 4);
      expect(picker.pick(now, screenOnToday: today)!.kind, ChatKind.screenStat);
      final soon = now.add(const Duration(minutes: 89));
      expect(
        picker.pick(soon, screenOnToday: today)!.kind,
        isNot(ChatKind.screenStat),
      );
      final later = now.add(const Duration(minutes: 90));
      expect(
        picker.pick(later, screenOnToday: today)!.kind,
        ChatKind.screenStat,
      );
    });

    test('when eligible, a fact about 40 % of the time', () {
      final picker = ChatPicker(Random(11));
      var facts = 0;
      var time = at(7);
      for (var i = 0; i < 2000; i++) {
        time = time.add(const Duration(minutes: 91));
        final chat = picker.pick(
          time,
          screenOnToday: const Duration(hours: 5),
          anyTime: true,
        )!;
        if (chat.kind == ChatKind.screenStat) facts++;
      }
      expect(facts, inInclusiveRange(700, 900));
    });
  });

  group('looks (AC6)', () {
    test('chatBubble carries the pose, prop, emote, button and reveal', () {
      const joke = OjoChat(
        kind: ChatKind.joke,
        text: 'Why?',
        punchline: 'Because!',
      );
      final bubble = chatBubble(joke, OverlayCorner.bottomLeft);
      expect(bubble.pose, 'peek');
      expect(bubble.actionLabel, 'Why?');
      expect(bubble.emote, isNull);
      expect(bubble.reveal, 'Because!');
      expect(bubble.revealLabel, 'Haha');
      expect(bubble.revealEmote, 'laugh');

      const fact = OjoChat(kind: ChatKind.screenStat, text: '1h on screen');
      final factBubble = chatBubble(fact, OverlayCorner.bottomLeft);
      expect(factBubble.pose, 'talk');
      expect(factBubble.prop, 'phone');
      expect(factBubble.actionLabel, 'Okay!');
      expect(factBubble.reveal, isNull);
    });
  });
}

void seasonAndNameTests() {
  group('Christmas season, Dec 16-25 (D46)', () {
    List<OjoChat> picks(DateTime t, {int n = 300}) {
      final p = ChatPicker(Random(3));
      return [for (var i = 0; i < n; i++) p.pick(t)!];
    }

    test('during the season about a third are Christmas chats', () {
      final chats = picks(DateTime(2026, 12, 20, 10));
      final season = chats.where((c) => c.kind == ChatKind.season).length;
      expect(season, inInclusiveRange(70, 140));
      for (final c in chats.where((c) => c.kind == ChatKind.season)) {
        expect(christmasLines.map((l) => l.text), contains(c.text));
      }
    });

    test('none before Dec 16 or after Dec 25', () {
      for (final t in [
        DateTime(2026, 12, 15, 10),
        DateTime(2026, 12, 26, 10),
      ]) {
        expect(picks(t).any((c) => c.kind == ChatKind.season), isFalse);
      }
    });

    test('a Christmas chat sparkles and says Merry', () {
      const chat = OjoChat(kind: ChatKind.season, text: 'x');
      expect(chat.emote, 'sparkles');
      expect(chat.pose, 'happy');
      expect(chat.button, 'Merry! 🎄');
    });
  });

  group("the user's name (D46)", () {
    List<String> texts(String? name, {int n = 300}) {
      final p = ChatPicker(Random(5));
      return [for (var i = 0; i < n; i++) p.pick(at(10), name: name)!.text];
    }

    test('with a name, some chats use the first name', () {
      final named = texts('Basty Bueno').where((t) => t.contains('Basty'));
      expect(named.length, inInclusiveRange(30, 110));
      expect(texts('Basty Bueno').any((t) => t.contains('Bueno')), isFalse);
    });

    test('no name, a blank one or one over 12 letters: never a {name}', () {
      for (final name in [null, '  ', 'Maximilianoooo']) {
        expect(texts(name).any((t) => t.contains('{name}')), isFalse);
        expect(texts(name).any((t) => t.contains('Maximil')), isFalse);
      }
    });
  });
}

void recapTests() {
  group('the nightly recap (D47)', () {
    test('counts sips, stretches and screen breaks', () {
      final chat = recapChat({
        ReminderKind.water: 6,
        ReminderKind.stretch: 3,
        ReminderKind.screenTime: 1,
      })!;
      expect(chat.text, 'Today: 6 sips, 3 stretches, 1 break 💛');
      expect(chat.kind, ChatKind.wellbeing);
    });

    test('one of each is singular; a short recap says Nice!', () {
      expect(
        recapChat({ReminderKind.water: 1})!.text,
        'Today: 1 sip. Nice! 💛',
      );
      expect(
        recapChat({ReminderKind.stretch: 1})!.text,
        'Today: 1 stretch. Nice! 💛',
      );
    });

    test('nothing done (or only bedtime): no recap, never a guilt trip', () {
      expect(recapChat({}), isNull);
      expect(recapChat({ReminderKind.bedtime: 1}), isNull);
      expect(recapChat({ReminderKind.water: 0}), isNull);
    });

    test('big numbers still fit the bubble', () {
      final chat = recapChat({
        ReminderKind.water: 12,
        ReminderKind.stretch: 10,
        ReminderKind.screenTime: 10,
      })!;
      expect(chat.text.runes.length, lessThanOrEqualTo(40));
    });
  });
}
