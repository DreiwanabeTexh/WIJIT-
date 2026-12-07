# Quickstart: check spec 006

```
flutter test test/domain/
dart analyze lib/domain test/domain
```

Expected: all pass. `ojo_brain_test.dart` simulates a full game session with `FakeContextGate`,
`WijitData.inMemory()` and `FakeClock`: no bubble during the game, one welcome-back bubble after two
free checks. Before the PR: `tool\check.ps1` -> `ALL CHECKS PASSED`.
