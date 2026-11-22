# WIJIT reference prototype (throwaway)

A clickable picture of how WIJIT should look and behave, built from placeholders so the team can see the target while the real parts are being written. **It is not the real app and is never shipped** (it lives in `tool/`, outside `lib/`).

| Part | In the prototype | Real owner |
|---|---|---|
| Screens (Home, Lists, Held back, Settings) | placeholder layout and sample data | Assets 1 |
| OJO's face | a purple blob with two eyes | Assets 2 |
| Decisions (hold soft nudges while gaming, show medicine reminders) | `proto_brain.dart`, a tiny stand-in | Dev 2 |
| Reminders, notes, alarms... | hard-coded `sample_data.dart` | Dev 3 |
| The bubble over other apps, permission flow, background switch | **real** (specs 005, 009, 011) | Dev 1 |

Run it on a phone: `flutter run -d <device-id> -t tool/prototype.dart`
(grant "Display over other apps" from the Settings tab first).

Try this: Settings -> turn on **Game mode (demo)** -> Home -> tap **Water**: nothing appears and the nudge shows up under **Held back**. Tap **Meds**: it still appears (hard reminder). Turn Game mode off: the held nudge shows.

Do not copy this code into `lib/`: the real screens, logic and data have their own specs.
