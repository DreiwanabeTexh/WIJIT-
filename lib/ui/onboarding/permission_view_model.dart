import 'package:flutter/foundation.dart';

import '../../platform/context_gate.dart';

/// The two special permissions OJO needs (constitution VI).
enum AppPermission {
  /// "Display over other apps": lets OJO appear over other apps.
  overlay,

  /// "Usage access": lets OJO know which app is in front (game detection).
  usageAccess,

  /// "Notifications": lets the keep-watch notice of background mode show.
  notifications,
}

/// State and steps of the progressive permission flow (spec 009).
///
/// Nothing is requested until the user has seen an explanation and pressed
/// Continue ([explain] then [confirm]). After the user is sent to system
/// settings, [onResumed] re-checks. The app keeps working with either
/// permission missing.
class PermissionViewModel extends ChangeNotifier {
  PermissionViewModel(this._gate);

  final ContextGate _gate;

  bool overlayGranted = false;
  bool usageGranted = false;
  bool notificationsGranted = false;

  /// Which permission's explanation is on screen, if any.
  AppPermission? explaining;

  /// True from the moment settings were opened until the user comes back.
  bool waitingForSettings = false;

  /// The last request could not open the settings screen.
  bool requestFailed = false;

  bool get canShowOverlay => overlayGranted;
  bool get canDetectGames => usageGranted;

  /// Reads the current state. Never requests anything.
  Future<void> refresh() async {
    overlayGranted = await _gate.hasOverlayPermission();
    usageGranted = await _gate.hasUsageAccess();
    notificationsGranted = await _gate.hasNotificationPermission();
    notifyListeners();
  }

  /// Show the plain-language explanation for [permission].
  void explain(AppPermission permission) {
    explaining = permission;
    requestFailed = false;
    notifyListeners();
  }

  /// "Not now": close the explanation without requesting.
  void decline() {
    explaining = null;
    notifyListeners();
  }

  /// "Continue": open the matching system settings screen (once until the user
  /// returns).
  Future<void> confirm() async {
    final permission = explaining;
    if (permission == null) return;
    explaining = null;
    if (waitingForSettings) {
      notifyListeners();
      return;
    }
    waitingForSettings = true;
    requestFailed = false;
    notifyListeners();
    try {
      switch (permission) {
        case AppPermission.overlay:
          await _gate.requestOverlayPermission();
        case AppPermission.usageAccess:
          await _gate.requestUsageAccess();
        case AppPermission.notifications:
          await _gate.requestNotificationPermission();
      }
    } catch (_) {
      waitingForSettings = false;
      requestFailed = true;
      notifyListeners();
    }
  }

  /// Call when the app returns to the foreground. Re-checks both permissions,
  /// which also catches a permission revoked while the app was away.
  Future<void> onResumed() async {
    waitingForSettings = false;
    await refresh();
  }
}
