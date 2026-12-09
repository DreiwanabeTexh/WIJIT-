import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/ui/theme/wj_theme.dart';
import 'package:wijit/ui/widgets/ojo.dart';
import 'package:wijit/ui/widgets/ojo_puppet.dart';
import 'package:wijit/ui/widgets/wj_widgets.dart';

void main() {
  test('OJO is the puppet wherever he is a character (72 dp and up)', () {
    // The flat `Ojo` stays for small icons and the pose picker, where only
    // distinct still pictures work. Anything drawn from 72 dp is a character
    // and must breathe and blink: use OjoPuppet.
    final big = RegExp(r'\bOjo\(([^)]*?)size:\s*(\d+(?:\.\d+)?)', dotAll: true);
    final offenders = <String>[];
    for (final f
        in Directory('lib')
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('.dart'))) {
      for (final m in big.allMatches(f.readAsStringSync())) {
        if (double.parse(m.group(2)!) >= 72) {
          offenders.add('${f.path}: Ojo(... size: ${m.group(2)})');
        }
      }
    }
    expect(offenders, isEmpty);
  });

  testWidgets('the empty state shows the puppet, asleep with its z\'s', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildWjTheme(WjColors.light),
        home: const Scaffold(body: EmptyState(title: 'Nothing here')),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(OjoPuppet), findsOneWidget);
    expect(find.byType(Ojo), findsNothing);
    final p = tester.widget<OjoPuppet>(find.byType(OjoPuppet));
    expect(p.pose, OjoPose.sleep);
    expect(p.zzz, isTrue);
    expect(tester.getSize(find.byType(OjoPuppet)).height, 140);
  });
}
