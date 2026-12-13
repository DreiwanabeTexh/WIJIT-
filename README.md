<div align="center">

<img src="assets/brand/app-icon.png" width="96" alt="WIJIT app icon">

<img src="assets/brand/wordmark-purple.png" width="220" alt="WIJIT">

### Your pocket-sized companion for everyday habits and reminders

A soft reminder app for Android. Instead of a loud alarm, a small mascot named **OJO** peeks in from the corner of your screen, says something short, and slips away on its own.

![Platform](https://img.shields.io/badge/platform-Android-7B6CD9)
![Flutter](https://img.shields.io/badge/Flutter-3.44-02569B?logo=flutter)
![Version](https://img.shields.io/badge/version-1.0-9C8CF0)
![Offline](https://img.shields.io/badge/data-100%25%20on%20device-4CAF50)

<img src="assets/ojo/ojo_idle.png" width="84" alt="OJO idle"> <img src="assets/ojo/ojo_happy.png" width="84" alt="OJO happy"> <img src="assets/ojo/ojo_talk.png" width="84" alt="OJO talking"> <img src="assets/ojo/ojo_peek.png" width="84" alt="OJO peeking"> <img src="assets/ojo/ojo_shh.png" width="84" alt="OJO shh"> <img src="assets/ojo/ojo_sleepy.png" width="84" alt="OJO sleepy">

</div>

---

## Meet OJO

<table>
<tr>
<td width="44%"><img src="docs/screenshots/peek.jpg" alt="OJO peeking over another app with a water reminder"></td>
<td>

OJO lives in the corner of your phone. When it's time to drink water, stretch or wind down for bed, he **peeks in over whatever app you're using**, shows a short speech bubble with a one-tap reply, and **leaves by himself after a few seconds**.

He never takes over the screen, never steals your taps, and **stays quiet while you're busy**. While you're gaming, watching fullscreen video, on a call or in Do Not Disturb, his nudges wait in a queue until you're free.

It's an accountability buddy, not a lockout tool.

</td>
</tr>
</table>

## Features

| | Feature | What it does |
|---|---|---|
| 👀 | **Corner peek** | OJO appears over other apps in a small, non-focusable corner window and leaves on his own. |
| 💧 | **Wellness nudges** | Water, stretch, screen-time and bedtime wind-down reminders, every 10 min to 4 h, only during the hours you choose. |
| ⏰ | **Hard reminders** | Alarms, medications, events and birthdays that ring even when the app is closed and come back after a reboot. |
| 🎮 | **Gaming Gate** | Detects games, fullscreen video, calls and Do Not Disturb, and holds soft nudges while you're busy. |
| 📥 | **Deferred queue** | Held nudges wait in a queue, and OJO welcomes you back when you're free. Nothing is lost. |
| 🤫 | **Quiet Apps** | Pick apps where OJO should never peek. |
| 🗒️ | **Notes and timers** | Quick notes, preset timers and a Pomodoro, all inside the app. |
| 🎭 | **A real character** | Six poses, blinking, props (a cup, a phone), moods and Taglish lines that change with the time of day. |
| 🔒 | **Private by design** | No internet permission, no accounts, no analytics. Everything stays on your phone. |

## Screenshots

<table>
<tr>
<td align="center"><img src="docs/screenshots/onboarding.jpg" width="200"><br><sub>Onboarding</sub></td>
<td align="center"><img src="docs/screenshots/home.jpg" width="200"><br><sub>Sanctuary home</sub></td>
<td align="center"><img src="docs/screenshots/reminders.jpg" width="200"><br><sub>Wellness nudges</sub></td>
<td align="center"><img src="docs/screenshots/edit-reminder.jpg" width="200"><br><sub>Edit a reminder</sub></td>
</tr>
<tr>
<td align="center"><img src="docs/screenshots/schedule.jpg" width="200"><br><sub>Meds, events, birthdays</sub></td>
<td align="center"><img src="docs/screenshots/queue.jpg" width="200"><br><sub>Deferred queue</sub></td>
<td align="center"><img src="docs/screenshots/quiet-apps.jpg" width="200"><br><sub>Gaming Gate and Quiet Apps</sub></td>
<td align="center"><img src="docs/screenshots/timers.jpg" width="200"><br><sub>Notes and timers</sub></td>
</tr>
</table>

## Why WIJIT

Students, gamers and young professionals spend hours a day on their phones, and basic self-care slips. The usual fixes don't stick:

| Problem | What goes wrong |
|---|---|
| **Cold alarms** | Stock alarms and calendar alerts get swiped away in under a second. |
| **Punishing limits** | App timers feel like punishment, so people tap "Ignore for today" and switch them off. |
| **Out of sight** | Habit trackers only work if you remember to open them. |

WIJIT goes to you instead, gently, and only when it won't get in the way. It supports **SDG 3 (Good Health and Well-being)**: hydration, medication adherence and less late-night doomscrolling.

## How it's built

```
Flutter / Dart        UI (MVVM), OJO's state machine, scheduler, suppression rules
      │  MethodChannel "com.wijit/context_gate"
Kotlin                thin native bridge: reports facts (foreground app, call, DND, fullscreen), shows the overlay
      │
SQLite (drift)        100% local storage
```

- **Native reports facts; Dart makes decisions.** All of OJO's logic is plain, testable Dart.
- **Progressive permissions.** Overlay and usage access are requested only when needed, each with a plain explanation first.
- **Class widget trees.** The app shell is `MyApp → MaterialApp → MyHomePage → Scaffold`, the speech bubble is `Container → Row → (Text, Button)`, and the quick-reminder bar is `Container → Row → Columns → (Icon, Container → Text)`.

More: [Architecture](docs/ARCHITECTURE.md) · [Decisions](docs/adr/) · [Privacy audit](docs/PRIVACY_AUDIT.md) · [Roadmap](ROADMAP.md)

## Getting started

You need Flutter 3.44+ (Dart 3.12+), the Android SDK, and an Android phone or emulator.

```bash
flutter pub get
flutter run          # run the app
flutter test         # unit and widget tests
dart analyze         # static analysis
patrol test          # end-to-end tests on an emulator
```

Release builds: [docs/RELEASE.md](docs/RELEASE.md). Team workflow and rules: [CONTRIBUTING.md](CONTRIBUTING.md).

## Project layout

```
lib/domain/     OJO's brain: state machine, scheduler, suppression policy, dialogue (pure Dart)
lib/data/       drift database and repositories
lib/platform/   native bridge contracts and channel clients
lib/ui/         screens, widgets, view-models
android/        Kotlin bridge, overlay and background service
assets/         OJO art, brand, fonts
test/           unit and widget tests
patrol_test/    end-to-end tests
specs/, docs/   feature specs, architecture, decisions
```

## Team KHABoRg

App Dev Final Project · BatStateU (CICS)

Bool, Regina Annemarie I. · Bueno, Sebastian Miguel A. · De Castro, Aldred Laurenze C. · Fanoga, Haidie N. · Talagtag, Karl Andrei C. (lead)
