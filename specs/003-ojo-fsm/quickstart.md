# Quickstart: check spec 003

No phone needed. From the repository root (Flutter on PATH):

```
flutter test test/domain/
dart analyze lib/domain test/domain
```

Expected: all tests pass in under 5 s; analyze reports no issues.

| What to check | Test file | Proves |
|---|---|---|
| Every busy / unknown / Quiet Apps / hard case | `suppression_policy_test.dart` | US1, FR-001..005, SC-001 |
| Peek, act, snooze, ignore retry, give up, overlay failure, busy D17, safety timeout | `ojo_state_machine_test.dart` | US2, FR-006..013, FR-019, SC-002, SC-003 |
| Line for every soft kind, no repeat, night 21:00–06:00, poses, button labels | `ojo_dialogue_test.dart` | US3, FR-014..018, SC-004 |

Before the pull request: `tool\check.ps1` must end with `ALL CHECKS PASSED`.
