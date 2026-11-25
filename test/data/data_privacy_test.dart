import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/db/wijit_database.dart';

/// Privacy & local-only verification for Dev 3's data layer (Constitution IV,
/// docs/PRIVACY_AUDIT.md).
void main() {
  const expectedTables = {
    'reminders',
    'reminder_instances',
    'deferred_queue',
    'notes',
    'timers',
    'meds',
    'med_dose_logs',
    'events',
    'quiet_apps',
    'settings',
  };

  const forbiddenPrivacyColumns = [
    'foreground_package',
    'foregroundpackage',
    'is_game_likely',
    'isgamelikely',
    'usage_stats',
    'usagestats',
    'is_in_call',
    'isincall',
    'is_fullscreen',
  ];

  const forbiddenNetworkPatterns = [
    'dart:html',
    'HttpClient',
    'package:http/',
    'package:dio/',
    'firebase',
    'analytics',
  ];

  test(
    'SQLite schema contains all 10 expected tables and zero foreground-app columns',
    () async {
      final db = WijitDatabase.inMemory();
      addTearDown(db.close);

      // Ensure schema is opened and created.
      final fkRow = await db.customSelect('PRAGMA foreign_keys').getSingle();
      expect(fkRow.read<int>('foreign_keys'), 1);

      final tableRows = await db
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'table' "
            "AND name NOT LIKE 'sqlite_%'",
          )
          .get();
      final tableNames = tableRows.map((r) => r.read<String>('name')).toSet();
      expect(tableNames, expectedTables);

      for (final table in tableNames) {
        final cols = await db.customSelect('PRAGMA table_info($table)').get();
        for (final col in cols) {
          final colName = col.read<String>('name').toLowerCase();
          for (final forbidden in forbiddenPrivacyColumns) {
            expect(
              colName,
              isNot(contains(forbidden)),
              reason:
                  'Table $table must never persist foreground-app fact "$colName"',
            );
          }
        }
      }
    },
  );

  test(
    'lib/data and Dev 3 view-models contain zero network or analytics imports',
    () {
      final files = <File>[
        ...Directory('lib/data')
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('.dart')),
        ...Directory('lib/ui')
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('_view_model.dart')),
      ];

      expect(files, isNotEmpty);
      for (final file in files) {
        final source = file.readAsStringSync();
        for (final pattern in forbiddenNetworkPatterns) {
          expect(
            source,
            isNot(contains(pattern)),
            reason: '${file.path} must stay 100% local (found "$pattern")',
          );
        }
      }
    },
  );
}
