# Spec 014 tasks

Each task: write the failing test first, watch it fail for the right reason, then the code.
No AI co-author trailers in commits.

## A. Contracts (platform, pure Dart) — Dev 3
- [x] A1 `OverlayRequest` gets optional `emote` (String?), `reveal` (String?: the punchline),
  `revealLabel` (String?), `revealEmote` (String?). In copyWith, toMap (only when set), ==, hashCode.
  Test: `test/platform/overlay_request_test.dart`.
- [x] A2 `ContextSnapshot` gets `screenOnToday` (Duration?) from `screenOnTodayMs`.
  Test: `test/platform/context_snapshot_test.dart`.
- [x] A3 `NudgeSettings` gets `chats` (`ChatFrequency { off, sometimes, often }`, default sometimes),
  parsed from `ui_prefs.json` key `chats`. Test: `test/platform/nudge_settings_test.dart`.

## B. Domain — Dev 3 for Dev 2's folder (review by Dev 2)
- [x] B1 Every line in `lib/domain/ojo_chat_lines.dart` ≤ 40 runes (AC7).
- [x] B2 `ChatPicker` (`lib/domain/ojo_chat.dart`): time-of-day weights, no repeats in the last 20,
  screen facts (AC4, AC5), returns an `OjoChat` (kind, text, punchline, pose, prop, emote, button).
- [x] B3 `OjoNudge.chat`; the state machine never retries, snoozes or holds a chat (AC1).
- [x] B4 `OjoDialogue.bubbleFor` builds a chat's bubble (AC6), sleepy rules don't apply (no chats
  at night).
- [x] B5 `OjoBrain` offers chats per AC2/AC3, minimal tone means off (AC6).

## C. Overlay and UI — Dev 3
- [x] C1 `EmoteBurst` widget (`lib/ui/widgets/emote_burst.dart`): pop, float up, fade, sparkle puff.
- [x] C2 `PeekComposition` draws the emote beside OJO; the overlay reads `emote`/`reveal*`; the
  first tap on a reveal swaps text, label and emote (no hop, no action); the second tap is normal.
- [x] C3 Home: some tap reactions pop an emote.
- [x] C4 Settings > OJO & peek: "OJO chats" Off/Sometimes/Often (saved in ui_prefs) and "Try a chat".

## D. Native and build — Dev 3 (as Dev 1)
- [x] D1 `ScreenSession.todayTotal(events, startOfDay, now, interactiveNow)` + snapshot
  `screenOnTodayMs`. Test: `ScreenSessionTest.kt`.
- [x] D2 `wijitExp` project arg: `.exp` id suffix and "WIJIT exp" label (AC10).

## E. Wrap-up
- [x] E1 `dart analyze` clean, `flutter test` green, `./gradlew test` green.
- [~] E2 On the phone: Try a chat (joke reveal, heart), a real chat after the cadence, exp app
  installs next to v1.0.
- [x] E3 `dev2-notes.md` D38 (chats, for Dev 2 to review), ROADMAP entry.
  E2 on the test phone (2026-12-09, build 2028): WIJIT exp installs next to v1.0; Try a chat shows
  check-ins with a heart, pep talks with sparkles, movie lines with a star, a one-liner with a laugh,
  a screen fact (7h 44m today, matching the phone's own usage log) and a joke whose "Why?" tap
  reveals the punchline. Still to see: a chat arriving by itself after the cadence.
