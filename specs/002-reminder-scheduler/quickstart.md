# Quickstart: check spec 002

```
flutter test test/domain/reminder_scheduler_test.dart
dart analyze lib/domain test/domain
```

Expected: all pass, no issues. The tests cover US1–US5: interval rhythm, timed schedules, the bedtime
pause, missed nudges, and soft-only scheduling. Before the PR: `tool\check.ps1` → `ALL CHECKS PASSED`.
