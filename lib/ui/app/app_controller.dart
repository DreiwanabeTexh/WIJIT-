import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../data/repositories/reminder_repository.dart';
import '../../data/wijit_data.dart';
import '../../domain/clock.dart';
import '../../domain/ojo_chat.dart';
import '../../platform/alarm_scheduler.dart';
import '../../platform/context_gate.dart';
import '../../platform/context_snapshot.dart';
import '../../platform/installed_apps.dart';
import '../../platform/overlay_request.dart';
import '../alarm/alarm_view_model.dart';
import '../events/events_view_model.dart';
import '../hub/hub_view_model.dart';
import '../meds/meds_view_model.dart';
import '../notes/notes_view_model.dart';
import '../onboarding/permission_view_model.dart';
import '../quiet_apps/quiet_apps_view_model.dart';
import '../timer/timer_view_model.dart';
import '../widgets/ojo.dart';
import 'reminder_types.dart';
import 'ui_prefs.dart';

/// Dev 3's view-models, built once the local database is open.
class AppModels {
  AppModels(
    WijitData data, {
    required AlarmScheduler alarms,
    required InstalledApps apps,
    required Clock clock,
  }) : hub = RepositoryHubViewModel.fromData(data, clock: clock),
       alarms = RepositoryAlarmViewModel(
         data.reminders,
         clock: clock,
         alarmScheduler: alarms,
       ),
       meds = RepositoryMedsViewModel(
         data.meds,
         clock: clock,
         alarmScheduler: alarms,
       ),
       events = RepositoryEventsViewModel(data.events, clock: clock),
       notes = RepositoryNotesViewModel(data.notes, clock: clock),
       timers = RepositoryTimerViewModel(data.timers, clock: clock),
       quietApps = RepositoryQuietAppsViewModel(
         installedApps: apps,
         quietApps: data.quietApps,
         clock: clock,
       ),
       reminders = data.reminders;

  final RepositoryHubViewModel hub;
  final RepositoryAlarmViewModel alarms;
  final RepositoryMedsViewModel meds;
  final RepositoryEventsViewModel events;
  final RepositoryNotesViewModel notes;
  final RepositoryTimerViewModel timers;
  final RepositoryQuietAppsViewModel quietApps;

  /// For title/message edits and creating soft reminders (the hub view-model only toggles them).
  final ReminderRepository reminders;

  Listenable get all =>
      Listenable.merge([hub, alarms, meds, events, notes, timers, quietApps]);

  Future<void> refreshAll() async {
    await Future.wait([
      hub.refresh(),
      alarms.refresh(),
      meds.refresh(),
      events.refresh(),
      notes.refresh(),
      timers.refresh(),
    ]);
    hub.startWatching();
  }

  void dispose() {
    hub.stopWatching();
    for (final m in <ChangeNotifier>[
      hub,
      alarms,
      meds,
      events,
      notes,
      timers,
      quietApps,
    ]) {
      m.dispose();
    }
  }
}

/// Sub-tabs of the Notes & Timers screen.
enum NotesSection { notes, timers }

/// One toast at a time (the design's `ToastLayer`).
typedef Toast = ({String text, OjoPose pose, int id});

/// App-wide state for the screens: theme and profile prefs, the permission flow,
/// the overlay bridge, toasts, the selected tab, and Dev 3's view-models.
class AppController extends ChangeNotifier {
  AppController({
    required this.gate,
    required this.prefs,
    required this.alarmScheduler,
    required this.installedApps,
    this.clock = const SystemClock(),
  }) : permissions = PermissionViewModel(gate) {
    prefs.addListener(notifyListeners);
    permissions.addListener(notifyListeners);
  }

  final ContextGate gate;
  final UiPrefs prefs;
  final AlarmScheduler alarmScheduler;
  final InstalledApps installedApps;
  final Clock clock;
  final PermissionViewModel permissions;

  AppModels? _models;
  bool _storageFailed = false;

  /// Null until the database opens (or if it never does: see [storageFailed]).
  AppModels? get models => _models;
  bool get storageFailed => _storageFailed;

  /// Plugs in the opened database (null = storage unavailable).
  Future<void> attach(WijitData? data) async {
    if (data == null) {
      _storageFailed = true;
      notifyListeners();
      return;
    }
    final m = AppModels(
      data,
      alarms: alarmScheduler,
      apps: installedApps,
      clock: clock,
    );
    _models = m;
    m.all.addListener(notifyListeners);
    notifyListeners();
    await m.refreshAll();
  }

  // ---- Navigation between the bottom tabs ----
  int _tab = 0;
  int get tab => _tab;
  void goTab(int i) {
    if (i == _tab) return;
    _tab = i;
    notifyListeners();
  }

  /// The Notes & Timers sub-tab, kept here so the Scaffold's FAB can follow it.
  NotesSection _notesSection = NotesSection.notes;
  NotesSection get notesSection => _notesSection;
  void goNotesSection(NotesSection s) {
    if (s == _notesSection) return;
    _notesSection = s;
    notifyListeners();
  }

  // ---- Toasts ----
  final ValueNotifier<Toast?> toast = ValueNotifier(null);
  Timer? _toastTimer;
  int _toastId = 0;

  void showToast(String text, [OjoPose pose = OjoPose.wave]) {
    toast.value = (text: text, pose: pose, id: ++_toastId);
    _toastTimer?.cancel();
    _toastTimer = Timer(
      const Duration(milliseconds: 2600),
      () => toast.value = null,
    );
  }

  // ---- Background mode (spec 011) ----
  bool background = false;

  Future<void> refreshBackground() async {
    try {
      background = await gate.isBackgroundRunning();
      notifyListeners();
    } on PlatformException {
      // Leave as is.
    }
  }

  Future<bool> setBackground(bool on) async {
    try {
      on ? await gate.startBackground() : await gate.stopBackground();
      background = on;
      notifyListeners();
      return true;
    } on PlatformException {
      return false;
    }
  }

  /// Called when the app comes back to the foreground.
  Future<void> onResumed() async {
    await permissions.onResumed();
    await refreshBackground();
    await _models?.hub.refreshSilently();
  }

  // ---- The real overlay ----

  OverlayCorner get corner =>
      _models?.hub.settings.overlayCorner ?? OverlayCorner.bottomRight;

  /// Shows a real OJO bubble over other apps. Returns a message for a toast on failure.
  Future<String?> testPeek(WjType type, {String? line, OjoPose? pose}) async {
    return _showOverlay(
      () async => OverlayRequest(
        pose: (pose ?? type.info.pose).assetPose,
        text: line ?? type.info.lines[prefs.tone]!,
        actionLabel: type.info.pill,
        corner: corner,
        retractSeconds: _models?.hub.settings.retractSeconds,
        prop: type.prop?.name,
      ),
    );
  }

  /// One picker for the app's life, so repeated tries vary like real chats
  /// (no repeats, at most one screen fact per 90 min).
  final _chats = ChatPicker(Random());

  /// Shows one of OJO's chats now ("Try a chat"), at any time of day, using
  /// the screen facts the gate knows (none if it cannot tell).
  Future<String?> testChat() => _showOverlay(_chatRequest);

  /// Shows a chat in one stage now ("Try a move", spec 015): [stage] is an
  /// overlay stage name such as `edge`, `walk` or `trip`.
  Future<String?> testMove(String stage) =>
      _showOverlay(() async => (await _chatRequest()).copyWith(stage: stage));

  Future<OverlayRequest> _chatRequest() async {
    ContextSnapshot? facts;
    try {
      facts = await gate.snapshot();
    } catch (_) {
      facts = null; // chat without screen facts
    }
    final chat = _chats.pick(
      DateTime.now(),
      anyTime: true,
      screenOnSince: facts?.screenOnSince,
      screenOnToday: facts?.screenOnToday,
      name: prefs.profileName,
    )!;
    return chatBubble(
      chat,
      corner,
      retractSeconds: _models?.hub.settings.retractSeconds,
    );
  }

  Future<String?> _showOverlay(Future<OverlayRequest> Function() build) async {
    if (!permissions.canShowOverlay) {
      return 'OJO needs "Display over other apps" first. Settings > Permissions.';
    }
    try {
      await gate.showOverlay(await build());
      return null;
    } on PlatformException catch (e) {
      return e.code == 'no_overlay_permission'
          ? 'OJO needs "Display over other apps" first.'
          : 'Could not show OJO.';
    }
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    toast.dispose();
    prefs.removeListener(notifyListeners);
    permissions.dispose();
    _models?.all.removeListener(notifyListeners);
    _models?.dispose();
    super.dispose();
  }
}

/// Makes the [AppController] reachable from any screen: `AppScope.of(context)`.
class AppScope extends InheritedNotifier<AppController> {
  const AppScope({
    super.key,
    required AppController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// Reads without subscribing (for callbacks).
  static AppController read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
