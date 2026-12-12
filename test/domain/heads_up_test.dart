import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/domain/heads_up.dart';
import 'package:wijit/domain/ojo_chat.dart';

final day = DateTime(2026, 12, 13);
DateTime at(int h, [int m = 0]) => DateTime(2026, 12, 13, h, m);

HeadsUp heads(
  HeadsUpKind kind,
  String title, {
  DateTime? when,
  bool allDay = false,
}) {
  final time = when ?? at(19);
  return HeadsUp(
    key: '${kind.name}:1:$time',
    kind: kind,
    title: title,
    at: time,
    from: time.subtract(const Duration(hours: 1)),
    until: time,
    allDay: allDay,
  );
}

void main() {
  group('headsUpChat (D48)', () {
    test('an event says what and how soon', () {
      final chat = headsUpChat(
        heads(HeadsUpKind.event, 'Group call: video edit'),
        at(18, 30),
      );
      expect(chat.kind, ChatKind.headsUp);
      expect(chat.text, 'Group call: video edit in 30 min 📅');
    });

    test('a med, an alarm and a birthday each have their own mark', () {
      expect(
        headsUpChat(heads(HeadsUpKind.med, 'Losartan 50 mg'), at(18)).text,
        'Losartan 50 mg in 1 h 💊',
      );
      expect(
        headsUpChat(heads(HeadsUpKind.alarm, 'Morning class'), at(18, 30)).text,
        'Morning class in 30 min ⏰',
      );
      expect(
        headsUpChat(heads(HeadsUpKind.birthday, "Lola's party"), at(18)).text,
        "Lola's party in 1 h 🎂",
      );
    });

    test(
      'the time left is rounded to 5 minutes, so a late check still reads well',
      () {
        // The brain checks every 30 s: one minute after the window opens.
        expect(
          headsUpChat(heads(HeadsUpKind.event, 'Call'), at(18, 1)).text,
          'Call in 1 h 📅',
        );
        expect(
          headsUpChat(heads(HeadsUpKind.event, 'Call'), at(17, 47)).text,
          'Call in 1 h 15 min 📅',
        );
        expect(
          headsUpChat(heads(HeadsUpKind.event, 'Call'), at(18, 56)).text,
          'Call in 5 min 📅',
        );
        expect(
          headsUpChat(heads(HeadsUpKind.event, 'Call'), at(18, 59)).text,
          'Call in a minute 📅',
        );
      },
    );

    test('an all-day event or birthday says "Today"', () {
      expect(
        headsUpChat(
          heads(HeadsUpKind.birthday, "Lola's birthday", allDay: true),
          at(9),
        ).text,
        "Today: Lola's birthday! 🎂",
      );
      expect(
        headsUpChat(
          heads(HeadsUpKind.event, 'Org fair', allDay: true),
          at(9),
        ).text,
        'Today: Org fair 📅',
      );
    });

    test('a long title is cut so the bubble stays short', () {
      final chat = headsUpChat(
        heads(HeadsUpKind.event, 'Thesis defense rehearsal with the panel'),
        at(18, 30),
      );
      expect(chat.text, 'Thesis defense rehears… in 30 min 📅');
      expect(chat.text.runes.length, lessThanOrEqualTo(40));
    });

    test('looks: talking pose, a "Got it!" button, no punchline', () {
      final chat = headsUpChat(heads(HeadsUpKind.med, 'Losartan'), at(18));
      expect(chat.pose, 'talk');
      expect(chat.button, 'Got it!');
      expect(chat.punchline, isNull);
    });
  });

  group('HeadsUp.isOpenAt', () {
    test('open from "from" up to, not including, "until"', () {
      final h = heads(HeadsUpKind.event, 'Call');
      expect(h.isOpenAt(at(17, 59)), isFalse);
      expect(h.isOpenAt(at(18)), isTrue);
      expect(h.isOpenAt(at(18, 59)), isTrue);
      expect(h.isOpenAt(at(19)), isFalse);
    });
  });
}
