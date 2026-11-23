# Hard Reminders on Android 13/14+: Exact Alarms vs. Foreground Service

**Author:** Dev 3 · **Checkpoint:** 6 (`docs/roles/dev3-data-features.md`) · **Date:** 2026-11-23  
**Shared with:** Dev 1 (Native + Overlay) and Dev 2 (Brain + Scheduler)

---

## 1. Question
How should WIJIT deliver **hard reminders** (alarms, medications, and scheduled events/birthdays) reliably on Android 13/14+ when the app is closed, the screen is off, the device is in deep Doze, or the phone reboots — without draining battery or undermining WIJIT's non-intrusive design (Constitution V)?

---

## 2. Measured Evidence Already in the Repo

### A. Foreground Service (`OjoService`, Spec 011)
From `specs/011-background-service/verification.md` (TECNO CL8 Android 15 phone + Pixel 8 Android 17 emulator):
- `OjoService` (`foregroundServiceType="specialUse"`) kept its headless Dart engine (`backgroundMain`) alive after recents swipe; a 20 s test nudge fired at +20.3 s over Settings.
- Under **forced deep Doze** (`dumpsys deviceidle force-idle deep`, screen off) and under **Battery Saver + `restricted` standby bucket**, the Dart `Timer` fired on time at +20.4 s.
- **Limits:**
  - Opt-in only (users can leave background mode OFF — Spec 011 FR-008).
  - Costs ~81.8 MB process PSS while idle (vs. 0 MB when not running).
  - **Untested / fragile in the wild:** hours-long overnight idle, aggressive OEM task killers (Xiaomi/MIUI, Huawei/EMUI, Oppo/ColorOS, TECNO/HiOS, Samsung Sleeping Apps) that terminate `specialUse` foreground services or freeze Dart timers despite AOSP Doze behavior.
  - Even with Spec 012's `BootReceiver`, if the user has background mode OFF, the foreground service will **not** be running at all.

### B. Android Exact Alarms (`AlarmManager.setAlarmClock`, Spec 012)
From `specs/012-alarms/spec.md` & `specs/012-alarms/verification.md` (Android 15 phone + Android 17 emulator):
- `AlarmManager.setAlarmClock` backed by `USE_EXACT_ALARM` (auto-granted at install on Android 13+, zero permission prompt) and `SCHEDULE_EXACT_ALARM` (up to Android 12L) wakes the CPU and screen even in deep Doze and with the app fully closed (`0.8 s` accuracy on physical phone, `2.1 s` on emulator).
- `AlarmRingService` uses `USAGE_ALARM`, so **Do Not Disturb lets the alarm sound through** (Android suppresses the full-screen UI during DND, falling back cleanly to sound + Stop/Snooze notification).
- `BootReceiver` (`RECEIVE_BOOT_COMPLETED`) re-arms all future stored alarms after reboot, rings alarms missed by `<= 30 min` immediately, and drops older missed alarms.
- **Limits:**
  - **One-shot only** at the native layer (`AlarmScheduler` rings once; Dart must schedule the next repeating occurrence on `rang` and reconcile all alarms on app startup).
  - **Force-stop (`Settings -> Force stop`):** Android intentionally cancels all `AlarmManager` alarms and suppresses `BOOT_COMPLETED` until the user opens the app again — Dart must call `reconcileAll()` on app startup.
  - **Play Store policy note:** `USE_EXACT_ALARM` is unrestricted for our **closed campus beta APK** (SDG 3 / university deployment). If WIJIT ever ships on Google Play, Play policy limits `USE_EXACT_ALARM` to primary alarm/calendar apps; a Play build would switch to `SCHEDULE_EXACT_ALARM` with a progressive Settings prompt (falling back to `setAndAllowWhileIdle` if denied).
  - **Timezone / clock changes:** Native `AlarmStore` persists absolute epoch milliseconds (`atMillis`), so Dart must re-reconcile wall-clock schedules (`timeOfDayMinutes`) whenever the app opens.

---

## 3. Recommendation: Split Delivery by Reminder Tier

**Do NOT rely solely on the foreground service for alarms or medication reminders.** Use **exact alarms (`AlarmScheduler`, Spec 012) IN ADDITION TO the foreground service (`OjoService`, Spec 011)**, divided cleanly by tier:

| Tier | Reminder Types | Delivery Mechanism | Why | Survives Reboot? | Survives BG Mode OFF? | Bypasses Game Gate & DND? |
|---|---|---|---|---|---|---|
| **Hard Loud** | **Alarms** (`ReminderKind.alarm`) and **Medications** (`Medication`) | **Exact Alarms (`AlarmScheduler` / `setAlarmClock`)** + Drift source of truth | SDG 3 medication adherence and wake-up alarms cannot miss because a user turned off background mode or an OEM killed `OjoService` overnight. | **Yes** (`BootReceiver` re-arms future alarms; rings missed `<= 30 min`). | **Yes** (works even when `OjoService` is OFF). | **Yes** (rings over games and through DND alarm category; 2-min auto-stop). |
| **Hard Quiet** | **Events & Birthdays** (`ScheduleEvent`) and **Short Timers** (`TimerEntry`) | **Foreground Service + OJO Overlay** when active (or high-priority local notification fallback if BG mode is off) | Birthdays and calendar events shouldn't hijack the lock screen at 3 AM with a siren, yet shouldn't be blocked by the game gate. | Re-evaluated by Dart scheduler after `BootReceiver` restarts `OjoService` (when BG mode is ON) or on next app open. | Re-evaluated on next app open (optional future enhancement: exact alarm for user-flagged urgent events). | Bypasses game gate; respects DND unless Dev 2 enables DND bypass in Spec 002. |
| **Soft Wellness** | **Water, Stretch, Bedtime, Screen-time** (`ReminderPriority.soft`) | **Foreground Service (`OjoService`) + Ephemeral OJO Bubble** (8–12 s, non-focusable) + Deferred Queue | Constitution V: soft nudges must NEVER ring loudly or steal focus; missing one overnight or when BG mode is off is harmless. | Resumes automatically if BG mode was ON (`BootReceiver` restarts `OjoService`). | No (opt-in by design). | **Suppressed & queued** during games, fullscreen video, calls, DND, and Quiet Apps. |

---

## 4. Dart-Side Responsibilities (Spec 008 / Dev 3 + Dev 2)

Because native `AlarmScheduler` (Spec 012) is intentionally stateless about recurrence rules (Constitution III: Kotlin performs actions only, Dart owns decisions), the Dart layer MUST enforce four invariants:

1. **Single source of truth in Drift (`reminders` & `meds`):** Every create, edit, enable/disable toggle, or delete immediately syncs the next single occurrence to `AlarmScheduler.schedule()` / `cancel()` using deterministic, non-colliding integer IDs:
   - Alarms: `alarmId` directly (or `100000 + reminder.id`)
   - Medication doses: deterministic composite ID per `(med.id, doseIndex)` (e.g., `200000 + med.id * 100 + doseIndex`) so multi-dose meds (e.g., 08:00 & 20:00) never overwrite each other.
2. **Re-arm repeating alarms on `AlarmEventType.rang`:** Subscribe to `AlarmScheduler.events` in both `main()` and `backgroundMain()`; when `rang` arrives for a repeating alarm or medication, compute the next future occurrence (strictly `> now`) and call `schedule()` immediately.
3. **Startup reconciliation (`reconcileAll(now)`):** On every app launch and `AppLifecycleState.resumed`, re-compute and re-arm all enabled alarms and medication doses and cancel stale pending native alarms. This automatically heals **Android force-stops**, **timezone/clock shifts**, and missed `rang` events while the app was closed.
4. **Past-time safety:** Never pass `at <= clock.now()` to `AlarmScheduler.schedule()` (which throws `AlarmRefused('time_in_past')`); always advance to the next valid future occurrence.

---

## 5. Summary for Defense & Campus Beta

- **Alarms & medications** rely on **Android `setAlarmClock` exact alarms (`USE_EXACT_ALARM`) + `BootReceiver`** in addition to Drift persistence — guaranteeing on-time delivery through deep Doze, DND, background-mode-off, and device reboots.
- **Soft wellness nudges** stay strictly on the **opt-in foreground service + non-focusable 8–12 s OJO overlay + deferred queue** — guaranteeing zero loud interruptions during games, calls, or sleep.
- **Residual OEM risk (honest note for beta):** Chinese OEM ROMs (MIUI, HiOS, ColorOS) may still restrict auto-start after reboot until the user exempts the app from battery optimization; our closed campus beta feedback form should record device model + Android version alongside missed-reminder reports.
