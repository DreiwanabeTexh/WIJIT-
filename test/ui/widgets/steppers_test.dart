import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/ui/theme/wj_theme.dart';
import 'package:wijit/ui/widgets/wj_widgets.dart';

/// Setting a time or a number must not take dozens of taps (UX fix): the
/// value itself opens a picker or a text box, and holding −/+ keeps going.
void main() {
  Future<int Function()> pump(
    WidgetTester tester,
    Widget Function(int value, ValueChanged<int> onChanged) build,
    int start,
  ) async {
    var value = start;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildWjTheme(WjColors.light),
        home: Scaffold(
          body: Center(
            child: StatefulBuilder(
              builder: (context, setState) =>
                  build(value, (v) => setState(() => value = v)),
            ),
          ),
        ),
      ),
    );
    return () => value;
  }

  group('TimeStepper', () {
    testWidgets('tapping the time opens a time picker and keeps the pick', (
      tester,
    ) async {
      final value = await pump(
        tester,
        (v, on) => TimeStepper(label: 'Remind me at', value: v, onChanged: on),
        8 * 60,
      );
      await tester.tap(find.bySemanticsLabel('Remind me at 8:00 AM. Change'));
      await tester.pumpAndSettle();
      expect(find.byType(TimePickerDialog), findsOneWidget);

      // Type it in rather than drag the dial.
      await tester.tap(find.byIcon(Icons.keyboard_outlined));
      await tester.pumpAndSettle();
      final fields = find.descendant(
        of: find.byType(TimePickerDialog),
        matching: find.byType(TextField),
      );
      await tester.enterText(fields.at(0), '4');
      await tester.enterText(fields.at(1), '20');
      await tester.tap(find.text('PM'));
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      expect(value(), 16 * 60 + 20);
      expect(find.text('4:20 PM'), findsOneWidget);
    });

    testWidgets('cancelling the picker keeps the old time', (tester) async {
      final value = await pump(
        tester,
        (v, on) => TimeStepper(label: 'From', value: v, onChanged: on),
        9 * 60,
      );
      await tester.tap(find.text('9:00 AM'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(value(), 9 * 60);
    });

    testWidgets('holding + keeps stepping until let go', (tester) async {
      final value = await pump(
        tester,
        (v, on) => TimeStepper(
          label: 'Remind me at',
          value: v,
          step: 5,
          onChanged: on,
        ),
        8 * 60,
      );
      final plus = find.bySemanticsLabel('Remind me at later');
      final gesture = await tester.startGesture(tester.getCenter(plus));
      await tester.pump(const Duration(milliseconds: 600)); // long press
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 100)); // frames
      }
      await gesture.up();
      await tester.pump();
      final held = value();
      expect(held, greaterThan(8 * 60 + 5 * 8), reason: 'many steps in 2 s');

      await tester.pump(const Duration(seconds: 1));
      expect(value(), held, reason: 'stops on release');
    });

    testWidgets('a single tap on − still moves one step', (tester) async {
      final value = await pump(
        tester,
        (v, on) => TimeStepper(
          label: 'Remind me at',
          value: v,
          step: 5,
          onChanged: on,
        ),
        8 * 60,
      );
      await tester.tap(find.bySemanticsLabel('Remind me at earlier'));
      await tester.pump();
      expect(value(), 8 * 60 - 5);
    });
  });

  group('NumberStepper', () {
    testWidgets('tapping the number lets you type it', (tester) async {
      final value = await pump(
        tester,
        (v, on) =>
            NumberStepper(value: v, unit: 'min', max: 180, onChanged: on),
        5,
      );
      await tester.tap(find.bySemanticsLabel('5 min. Change'));
      await tester.pumpAndSettle();
      expect(find.text('How many minutes?'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '25');
      await tester.tap(find.text('Set'));
      await tester.pumpAndSettle();
      expect(value(), 25);
    });

    testWidgets('a typed number is kept inside min and max', (tester) async {
      final value = await pump(
        tester,
        (v, on) => NumberStepper(
          value: v,
          unit: 'min',
          min: 10,
          max: 240,
          onChanged: on,
        ),
        90,
      );
      await tester.tap(find.bySemanticsLabel('90 min. Change'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '999');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(value(), 240);
    });

    testWidgets('holding + keeps counting', (tester) async {
      final value = await pump(
        tester,
        (v, on) =>
            NumberStepper(value: v, unit: 'min', max: 180, onChanged: on),
        1,
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.bySemanticsLabel('More')),
      );
      await tester.pump(const Duration(milliseconds: 600));
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 100)); // frames
      }
      await gesture.up();
      await tester.pump();
      expect(value(), greaterThan(10));
    });
  });
}
