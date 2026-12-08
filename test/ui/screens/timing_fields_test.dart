import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/ui/app/reminder_drafts.dart';
import 'package:wijit/ui/app/reminder_types.dart';
import 'package:wijit/ui/screens/reminder_editor.dart';
import 'package:wijit/ui/theme/wj_theme.dart';

void main() {
  testWidgets('a custom interval can step down past the presets to 10 min', (
    tester,
  ) async {
    final d = EditDraft(type: WjType.screen, title: 'Doomscroll check');
    await tester.pumpWidget(
      MaterialApp(
        theme: buildWjTheme(WjColors.light),
        home: Scaffold(
          body: SingleChildScrollView(
            child: StatefulBuilder(
              builder: (context, setState) =>
                  TimingFields(d: d, onChanged: () => setState(() {})),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Custom'));
    await tester.pump();
    expect(d.intervalMinutes, 90);
    for (var i = 0; i < 8; i++) {
      await tester.tap(find.bySemanticsLabel('Less'));
      await tester.pump();
    }
    expect(
      d.intervalMinutes,
      10,
      reason: 'passing 60 (the 1h chip) keeps Custom',
    );
    expect(find.bySemanticsLabel('Less'), findsOneWidget);

    await tester.tap(find.text('45m'));
    await tester.pump();
    expect(d.intervalMinutes, 45);
    expect(
      find.bySemanticsLabel('Less'),
      findsNothing,
      reason: 'a preset hides it',
    );
  });
}
