import 'package:wijit/data/fakes/in_memory_event_repository.dart';
import 'package:wijit/data/fakes/in_memory_med_repository.dart';
import 'package:wijit/data/fakes/in_memory_note_repository.dart';
import 'package:wijit/data/fakes/in_memory_timer_repository.dart';

import '../contracts/feature_repository_contracts.dart';

void main() {
  runNoteRepositoryContractTests(() async => InMemoryNoteRepository());
  runTimerRepositoryContractTests(() async => InMemoryTimerRepository());
  runMedRepositoryContractTests(() async => InMemoryMedRepository());
  runEventRepositoryContractTests(() async => InMemoryEventRepository());
}
