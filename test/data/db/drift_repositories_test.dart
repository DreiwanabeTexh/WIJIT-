import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/db/drift_deferred_queue_repository.dart';
import 'package:wijit/data/db/drift_event_repository.dart';
import 'package:wijit/data/db/drift_med_repository.dart';
import 'package:wijit/data/db/drift_note_repository.dart';
import 'package:wijit/data/db/drift_quiet_apps_repository.dart';
import 'package:wijit/data/db/drift_reminder_repository.dart';
import 'package:wijit/data/db/drift_settings_repository.dart';
import 'package:wijit/data/db/drift_timer_repository.dart';
import 'package:wijit/data/db/wijit_database.dart';

import '../contracts/core_repository_contracts.dart';
import '../contracts/feature_repository_contracts.dart';

void main() {
  WijitDatabase openMemoryDb() {
    final db = WijitDatabase.inMemory();
    addTearDown(db.close);
    return db;
  }

  group('Drift repositories (in-memory SQLite)', () {
    runReminderRepositoryContractTests(
      () async => DriftReminderRepository(openMemoryDb()),
    );
    runDeferredQueueRepositoryContractTests(
      () async => DriftDeferredQueueRepository(openMemoryDb()),
    );
    runQuietAppsRepositoryContractTests(
      () async => DriftQuietAppsRepository(openMemoryDb()),
    );
    runSettingsRepositoryContractTests(
      () async => DriftSettingsRepository(openMemoryDb()),
    );
    runNoteRepositoryContractTests(
      () async => DriftNoteRepository(openMemoryDb()),
    );
    runTimerRepositoryContractTests(
      () async => DriftTimerRepository(openMemoryDb()),
    );
    runMedRepositoryContractTests(
      () async => DriftMedRepository(openMemoryDb()),
    );
    runEventRepositoryContractTests(
      () async => DriftEventRepository(openMemoryDb()),
    );
  });
}
