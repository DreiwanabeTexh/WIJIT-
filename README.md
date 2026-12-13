<div align="center">

<img src="docs/screenshots/banner.png" alt="WIJIT: your pocket-sized companion for habits and reminders" width="100%">

<br>

![Android](https://img.shields.io/badge/Android-only-655497?style=for-the-badge&logo=android&logoColor=white)
![Flutter](https://img.shields.io/badge/Flutter-3.44-655497?style=for-the-badge&logo=flutter&logoColor=white)
![Kotlin](https://img.shields.io/badge/Kotlin-bridge-655497?style=for-the-badge&logo=kotlin&logoColor=white)
![Version](https://img.shields.io/badge/version-1.0-B9A4EA?style=for-the-badge)
![Tests](https://img.shields.io/badge/tests-1165%20passing-4C3E7E?style=for-the-badge)
![Internet](https://img.shields.io/badge/internet%20permission-none-4C3E7E?style=for-the-badge)

**[Meet OJO](#-meet-ojo) · [Features](#-features) · [Screens](#-a-tour-of-the-app) · [How it works](#-how-it-works) · [Privacy](#-privacy) · [Build it](#-build-and-run) · [Team](#-team-khaborg)**

</div>

---

> **Stock alarms get swiped away in under a second. App timers feel like punishment. Habit trackers only work if you remember to open them.**
>
> WIJIT does it differently. A small mascot named **OJO** peeks in from the corner of your screen, *over whatever app you're using*, says something short and kind, and slips away on his own. And when you're busy, he waits.

<table>
<tr>
<td width="50%" align="center">
<img src="docs/screenshots/peek.gif" width="330" alt="OJO peeking over a calculator app with a water reminder"><br>
<sub><b>A real peek.</b> OJO shows up over another app, offers a one-tap reply, then leaves by himself.</sub>
</td>
<td width="50%" align="center">
<img src="docs/screenshots/home-ojo.gif" width="380" alt="OJO animated on the home screen"><br><br>
<sub><b>Always here for you.</b> On the home screen OJO blinks, breathes, greets you by name and hops when you tap him.</sub>
</td>
</tr>
</table>

## ✨ At a glance

<table>
<tr>
<td align="center" width="16%"><h3>6</h3><sub>OJO poses, plus moods and props</sub></td>
<td align="center" width="16%"><h3>4</h3><sub>"busy" signals OJO respects</sub></td>
<td align="center" width="16%"><h3>~10 s</h3><sub>then the peek leaves on its own</sub></td>
<td align="center" width="16%"><h3>10–240</h3><sub>minutes, your custom nudge interval</sub></td>
<td align="center" width="16%"><h3>0</h3><sub>internet access, accounts or analytics</sub></td>
<td align="center" width="16%"><h3>1,165</h3><sub>automated tests</sub></td>
</tr>
</table>

## 🐾 Meet OJO

<p align="center">
<img src="assets/ojo/ojo_idle.png" width="110" alt="idle">
<img src="assets/ojo/ojo_happy.png" width="110" alt="happy">
<img src="assets/ojo/ojo_talk.png" width="110" alt="talk">
<img src="assets/ojo/ojo_peek.png" width="110" alt="peek">
<img src="assets/ojo/ojo_shh.png" width="110" alt="shh">
<img src="assets/ojo/ojo_sleepy.png" width="110" alt="sleepy">
<br>
<sub><b>idle</b> &nbsp;·&nbsp; <b>happy</b> &nbsp;·&nbsp; <b>talk</b> &nbsp;·&nbsp; <b>peek</b> &nbsp;·&nbsp; <b>shh</b> &nbsp;·&nbsp; <b>sleepy</b></sub>
</p>

OJO isn't a notification with a face. He's a little character with his own personality:

- 🎭 **He moves.** A front-facing puppet that blinks, breathes, waves and hops. He walks in, runs, trips, sneaks a peek or leans in from the edge.
- ☕ **He matches the reminder.** He holds a **cup** for water and a **phone** for screen time, waves for stretch, and looks sleepy at bedtime.
- 💬 **He talks like a friend.** His Taglish lines change with the time of day, never repeat back to back, and stay short (40 characters or less) so the bubble stays small.
- 🎚️ **You pick his tone.** Choose **cheerful**, **chill** or **minimal**, or write your own line in "What OJO says".
- 🙂 **He never guilt-trips.** If you ignore him, he comes back once with a "no rush" line, and never with a sad face.
- 😤 **He has feelings.** Poke him five times fast and he pouts. He has sad and grumpy faces, and he gets extra sparkly at Christmas.
- 👋 **He notices you.** He uses your first name, says "welcome back" after a busy stretch, and gives you a short recap in the evening.

## 🚀 Features

<table>
<tr>
<td width="50%" valign="top">

### 👀 Corner peek
- Appears in a **small corner window over any app**
- **Never steals focus.** Your game, video or typing keeps working underneath
- One-tap reply pill ("On it!", "In a bit")
- **Leaves by himself after about 10 seconds**
- **Test a peek** from the menu to see it any time

</td>
<td width="50%" valign="top">

### 💧 Wellness nudges
- **Water**, **stretch / stand up**, **screen time**, **doomscroll check**, **bedtime wind-down**
- Every 1 h, 2 h, 3 h, or **custom from 10 to 240 minutes**
- Only during **your hours** (for example 9 AM to 9 PM)
- Wind-down starts an hour before bedtime. Water and stretch go quiet overnight
- Stretches change when you're **lying down**

</td>
</tr>
<tr>
<td valign="top">

### 🎮 Gaming Gate
OJO stays quiet while you're:
- 🎮 playing a **mobile game**, or in an app on your **Quiet Apps** list
- 📺 watching **fullscreen landscape video**
- 📞 on a **phone or voice call**
- 🔕 in **Do Not Disturb**

Soft nudges are **held, not lost**. Meds, alarms and events still get through, gently.

</td>
<td valign="top">

### 📥 Deferred queue
- Everything held while you were busy waits in the **Queue**
- Each card says **why** it was held ("Suppressed: Mobile game") and when it was due
- **Done**, **Snooze** or **Dismiss** each one, or **Mark all done**
- About a minute after you're free, OJO brings back the most useful one with a **welcome back**

</td>
</tr>
<tr>
<td valign="top">

### ⏰ Hard reminders
- **Alarms** that ring even when the app is closed, including on the lock screen
- **Medications** with dose and dosage, plus a log of every dose taken
- **Events** and yearly **birthdays**
- **Heads-ups** before events, med doses and alarms, even during a snooze
- Everything is set again **after the phone restarts**

</td>
<td valign="top">

### 🗒️ Built-in tools
- **Notes**, all on the phone
- **Timers** with 5 min, 10 min and **25 min Pomodoro** presets, or your own length
- **Today** list with your progress ("0 of 10 done. Lovely pace.")
- **Quick reminders** bar: water, stretch, screen time and bedtime in one tap
- **Dark mode**, and **sample data** to try everything fast

</td>
</tr>
</table>

## 📱 A tour of the app

### 1. Say hi to OJO
A short onboarding: tell OJO your name (or continue as a guest), meet him, pick what you want help with, then allow permissions one at a time, each with a plain reason first.

<p align="center">
<img src="docs/screenshots/splash.jpg" width="200" alt="Splash">
<img src="docs/screenshots/onboarding.jpg" width="200" alt="Your name">
<img src="docs/screenshots/hi-ojo.jpg" width="200" alt="Hi, I'm OJO">
<img src="docs/screenshots/pick-reminders.jpg" width="200" alt="Pick what to help with">
</p>

### 2. The Sanctuary, your home base
Your home screen: OJO greets you, the **Deferred Queue** card shows what waited for you, the **Quick reminders** bar is one tap away, and **Today** lists what's next. The menu holds OJO's settings, Quiet Apps, Test a peek and dark mode.

<p align="center">
<img src="docs/screenshots/home.jpg" width="200" alt="Home">
<img src="docs/screenshots/drawer.jpg" width="200" alt="Menu">
<img src="docs/screenshots/reminders.jpg" width="200" alt="Wellness nudges">
<img src="docs/screenshots/edit-reminder.jpg" width="200" alt="Edit a reminder">
</p>

### 3. Your schedule, your quiet, your tools
Medications, events and birthdays on one list. The Gaming Gate and Quiet Apps decide when OJO stays quiet. The Queue keeps what he held, and Notes and Timers are built in.

<p align="center">
<img src="docs/screenshots/schedule.jpg" width="200" alt="Schedule">
<img src="docs/screenshots/quiet-apps.jpg" width="200" alt="Quiet Apps and Gaming Gate">
<img src="docs/screenshots/queue.jpg" width="200" alt="Deferred queue">
<img src="docs/screenshots/timers.jpg" width="200" alt="Timers">
</p>

## 🧠 How it works

**What happens when a nudge is due:**

```mermaid
flowchart LR
    A([Nudge is due]) --> B{Inside your hours?}
    B -- no --> Z([Wait for tomorrow])
    B -- yes --> C{Are you busy?<br/>game · video · call · DND<br/>or a Quiet App}
    C -- yes --> Q[(Deferred Queue)]
    Q -- "you're free again" --> W([OJO: welcome back!])
    C -- no --> P([OJO peeks in the corner])
    P --> T{You tap?}
    T -- yes --> D([Done, OJO hops and leaves])
    T -- "no, ~10 s" --> R([He leaves and tries once more later, no guilt])
```

**The architecture:** native code reports facts, Dart makes every decision.

```mermaid
flowchart TB
    subgraph Flutter["Flutter / Dart"]
        UI["UI and view-models (MVVM)"]
        Brain["OJO's brain<br/>state machine · scheduler · suppression · dialogue"]
    end
    subgraph Android["Kotlin bridge"]
        Gate["Context gate<br/>foreground app · call · DND · fullscreen"]
        Overlay["Corner overlay window<br/>non-focusable"]
        Svc["Background service · alarms · reboot"]
    end
    DB[("SQLite via drift<br/>100% on the phone")]
    UI --> Brain
    Brain <--> DB
    UI <--> DB
    Brain -- "MethodChannel" --> Gate
    Brain --> Overlay
    Svc --> Brain
```

<details>
<summary><b>The three class widget trees, as built in the app</b></summary>

<br>

| Where | Widget tree |
|---|---|
| **App shell** (the Sanctuary) | `MyApp → MaterialApp → MyHomePage → Scaffold` (with Drawer, FAB and BottomNavigationBar) |
| **Speech bubble** (the peek) | `Container → Row → (Text, Button)` |
| **Quick-reminder bar** (home) | `Container → Row → Column × 4 → (Icon, Container → Text)` for water, stretch, screen time and bedtime |

```mermaid
flowchart LR
    MyApp --> MaterialApp --> MyHomePage --> Scaffold
    C1[Container] --> R1[Row] --> T1[Text] & B1[Button]
    C2[Container] --> R2[Row] --> Col[Column × 4]
    Col --> I[Icon]
    Col --> C3[Container] --> T2[Text]
```

</details>

<details>
<summary><b>Tech stack</b></summary>

<br>

| Layer | Built with |
|---|---|
| App and UI | Flutter 3.44, Dart 3.12, MVVM view-models |
| OJO's brain | Pure Dart: finite state machine, scheduler, suppression policy, dialogue (no Flutter imports, fully unit-tested) |
| Native bridge | Kotlin: `UsageStatsManager`, call and DND state, fullscreen check, overlay window with `FLAG_NOT_FOCUSABLE`, foreground service, exact alarms, boot receiver |
| Storage | SQLite with drift, 10 tables, schema migrations, WAL |
| Testing | `flutter test` (unit + widget), Kotlin unit tests, Patrol end-to-end tests on an emulator, GitHub Actions CI on every pull request |
| Fonts and art | Sinar Grotesk, Barlow Semi Condensed, Concert One; OJO drawn by the team's assets members |

</details>

## 🔒 Privacy

WIJIT was built to be trusted:

- 🚫 **No internet permission at all.** The app can't send anything anywhere.
- 📵 **No accounts, no ads, no analytics.** Your name is optional and stays on the phone.
- 🧭 **Foreground-app checks happen on the device** and are never saved or sent.
- 🔑 **Permissions are asked for one at a time,** only when needed, with a plain explanation first: display over other apps (for the peek) and usage access (for the Gaming Gate).
- 📄 Full details in the [privacy audit](docs/PRIVACY_AUDIT.md).

<p align="center"><img src="docs/screenshots/about-privacy.jpg" width="220" alt="About and privacy"></p>

## 🌱 Why it matters

WIJIT supports **UN SDG 3: Good Health and Well-being.** It helps with drinking enough water, taking medication on time, moving during long sitting sessions, and cutting down late-night doomscrolling. It does all this without punishing anyone, because reminders people actually like are reminders people keep.

## ✅ Tested on a real phone

Every busy signal (a game, fullscreen YouTube, a call and Do Not Disturb) was checked on a **TECNO CL8 running Android 16**. Each one held the nudge, and OJO welcomed the user back afterwards. Alarms were checked with the app closed and after a restart. Details are in [`specs/006-deferred-queue/verification.md`](specs/006-deferred-queue/verification.md).

## 🛠️ Build and run

You need Flutter 3.44+ (Dart 3.12+), the Android SDK, and an Android phone or emulator.

```bash
flutter pub get
flutter run                                   # run the app
flutter test                                  # unit and widget tests
dart analyze                                  # static analysis
cd android && ./gradlew testDebugUnitTest     # Kotlin tests
patrol test                                   # end-to-end tests on an emulator
```

Release builds: [`docs/RELEASE.md`](docs/RELEASE.md) · Team workflow: [`CONTRIBUTING.md`](CONTRIBUTING.md)

<details>
<summary><b>Project layout</b></summary>

```
lib/domain/     OJO's brain: state machine, scheduler, suppression, dialogue (pure Dart)
lib/data/       drift database, repositories, feature logic
lib/platform/   native bridge contracts and channel clients
lib/background/ the brain runner for the background service
lib/ui/         screens, widgets, view-models
android/        Kotlin bridge, overlay, background service, alarms
assets/         OJO art and puppet parts, brand, fonts
test/           unit and widget tests
patrol_test/    end-to-end tests
specs/          one folder per feature: spec, plan, tasks, verification
docs/           PRD, architecture, decisions (ADRs), privacy audit, release notes
```

</details>

## 🗺️ Roadmap

| Phase | Goal | Status |
|---|---|---|
| 1. Core engine | Sanctuary UI and the Kotlin bridge that shows the overlay | ✅ Done |
| 2. Logic and Gaming Gate | OJO's state machine; no interruptions during games, video, calls or DND | ✅ Done |
| 3. Feature complete and beta | Notes, alarms, timers, meds, events, onboarding, a signed release APK | ✅ Done |
| 4. Final defense | v1.0 frozen and tagged, demo and presentation | 🎤 Now |

Full checklist: [`ROADMAP.md`](ROADMAP.md) · Architecture: [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) · Decisions: [`docs/adr/`](docs/adr/)

## 👥 Team KHABoRg

<p align="center">
<img src="assets/brand/app-icon.png" width="72" alt="WIJIT icon"><br>
<b>App Dev Final Project</b> · Batangas State University (CICS)
</p>

<p align="center">
Bool, Regina Annemarie I. · Bueno, Sebastian Miguel A. · De Castro, Aldred Laurenze C. · Fanoga, Haidie N. · Talagtag, Karl Andrei C. (lead)
</p>

<p align="center"><sub>Made with 💜 and a lot of water breaks.</sub></p>
