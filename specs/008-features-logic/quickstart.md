# Quickstart: Validating Spec 008 Feature Logic

```bash
dart analyze
flutter test test/data/features/
flutter test test/data/data_purity_test.dart test/data/data_privacy_test.dart
flutter test
```

Expected:
- `dart analyze` reports `No issues found!`.
- All feature logic tests (notes, alarms + exact-alarm sync, timers, meds + dose windows + exact-alarm sync, events + leap-day birthdays, unified due aggregator, and alarm/med view-model sync) pass with `FakeClock` and `FakeAlarmScheduler` in under 5 seconds with no device.
