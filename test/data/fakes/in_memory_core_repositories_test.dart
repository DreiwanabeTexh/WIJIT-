import 'package:wijit/data/fakes/in_memory_deferred_queue_repository.dart';
import 'package:wijit/data/fakes/in_memory_quiet_apps_repository.dart';
import 'package:wijit/data/fakes/in_memory_reminder_repository.dart';
import 'package:wijit/data/fakes/in_memory_settings_repository.dart';

import '../contracts/core_repository_contracts.dart';

void main() {
  runReminderRepositoryContractTests(() async => InMemoryReminderRepository());
  runDeferredQueueRepositoryContractTests(
    () async => InMemoryDeferredQueueRepository(),
  );
  runQuietAppsRepositoryContractTests(
    () async => InMemoryQuietAppsRepository(),
  );
  runSettingsRepositoryContractTests(
    () async => InMemorySettingsRepository(),
  );
}
