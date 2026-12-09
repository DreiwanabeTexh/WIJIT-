import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../app/app_controller.dart';
import '../theme/wj_theme.dart';
import '../widgets/ojo.dart';
import '../widgets/wj_widgets.dart';
import 'add_reminder_screen.dart';
import 'notes_timers_screen.dart';
import 'queue_screen.dart';
import 'reminders_screen.dart';
import 'sanctuary_screen.dart';

const _nav = [
  (LucideIcons.house, 'Home'),
  (LucideIcons.bellRing, 'Reminders'),
  (LucideIcons.notebookPen, 'Notes'),
  (LucideIcons.inbox, 'Queue'),
];

/// The body of [MyHomePage]'s Scaffold once onboarded: the four main tabs.
/// Settings, Quiet apps and the rest live in the drawer.
///
/// The tab bar, side menu and floating action button are the Scaffold's own
/// `bottomNavigationBar`, `drawer` and `floatingActionButton` (see main.dart).
class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return Stack(
      children: [
        IndexedStack(
          index: app.tab,
          // IndexedStack keeps the hidden tabs alive; their tickers (OJO's
          // breathing and blinking, the entrance animations) must not run.
          children: [
            for (final (i, tab) in const [
              SanctuaryScreen(),
              RemindersScreen(),
              NotesTimersScreen(),
              QueueScreen(),
            ].indexed)
              TickerMode(enabled: app.tab == i, child: tab),
          ],
        ),
        const ToastLayer(bottom: 96),
      ],
    );
  }
}

/// Material [BottomNavigationBar]: `currentIndex` shows the open tab and
/// `onTap(int index)` switches it.
class WjBottomNav extends StatelessWidget {
  const WjBottomNav({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final c = context.wj;
    final waiting = waitingCount(app);
    const labelStyle = TextStyle(
      fontFamily: WjFonts.sans,
      fontFamilyFallback: WjFonts.sansFallback,
      fontSize: 12.5,
      height: 16 / 12.5,
    );

    Widget icon(IconData data, bool active, int badge) {
      final glyph = Icon(data, size: 21);
      return AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        width: 56,
        height: 30,
        margin: const EdgeInsets.only(bottom: 4),
        decoration: BoxDecoration(
          color: active ? c.tint2 : Colors.transparent,
          borderRadius: BorderRadius.circular(15),
        ),
        alignment: Alignment.center,
        child: badge > 0
            ? Badge(
                label: Text('$badge'),
                backgroundColor: c.primary,
                textColor: c.onPrimary,
                child: glyph,
              )
            : glyph,
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: c.line)),
      ),
      child: BottomNavigationBar(
        currentIndex: app.tab,
        onTap: app.goTab,
        type: BottomNavigationBarType.fixed,
        backgroundColor: c.surface,
        elevation: 0,
        selectedItemColor: c.ink,
        unselectedItemColor: c.ink2,
        selectedIconTheme: IconThemeData(color: c.onTint),
        selectedLabelStyle: labelStyle.copyWith(fontWeight: FontWeight.w600),
        unselectedLabelStyle: labelStyle.copyWith(fontWeight: FontWeight.w500),
        selectedFontSize: 12.5,
        unselectedFontSize: 12.5,
        items: [
          for (var i = 0; i < _nav.length; i++)
            BottomNavigationBarItem(
              icon: icon(_nav[i].$1, false, i == 3 ? waiting : 0),
              activeIcon: icon(_nav[i].$1, true, i == 3 ? waiting : 0),
              label: _nav[i].$2,
              tooltip: i == 2 ? 'Notes & Timers' : _nav[i].$2,
            ),
        ],
      ),
    );
  }
}

/// The Scaffold's `floatingActionButton` for the open tab, or null when the
/// tab has no single main action.
Widget? homeFab(BuildContext context, AppController app) {
  final c = context.wj;
  Widget fab(String label, IconData icon, Widget page, {String? tag}) =>
      FloatingActionButton.extended(
        key: ValueKey(label),
        heroTag: tag ?? label,
        onPressed: app.models == null
            ? null
            : () => Navigator.of(context).push(wjRoute(page)),
        backgroundColor: c.primary,
        foregroundColor: c.onPrimary,
        elevation: 2,
        highlightElevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        icon: Icon(icon),
        label: Text(
          label,
          style: WjText.label.copyWith(fontWeight: FontWeight.w600),
        ),
      );

  return switch (app.tab) {
    // Home keeps the classic round FAB so it doesn't cover the Today list.
    0 => FloatingActionButton(
      key: const ValueKey('home-fab'),
      heroTag: 'home-fab',
      tooltip: 'Add reminder',
      onPressed: app.models == null
          ? null
          : () =>
                Navigator.of(context).push(wjRoute(const AddReminderScreen())),
      backgroundColor: c.primary,
      foregroundColor: c.onPrimary,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: const Icon(LucideIcons.plus),
    ),
    1 => fab('Add reminder', LucideIcons.plus, const AddReminderScreen()),
    2
        when app.notesSection == NotesSection.notes &&
            (app.models?.notes.notes.isNotEmpty ?? false) =>
      fab('New note', LucideIcons.plus, const NoteEditorScreen()),
    _ => null,
  };
}

/// Deferred nudges still waiting (not snoozed into the future).
int waitingCount(AppController app) {
  final q = app.models?.hub.deferredQueue ?? const [];
  final now = app.clock.now();
  return q.where((n) {
    final until = app.prefs.snoozedUntil(n.id);
    return until == null || !until.isAfter(now);
  }).length;
}

/// The dark pill toast with OJO's face (`ToastLayer`).
class ToastLayer extends StatelessWidget {
  const ToastLayer({super.key, this.bottom = 120});
  final double bottom;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final c = context.wj;
    return ValueListenableBuilder<Toast?>(
      valueListenable: app.toast,
      builder: (context, t, _) {
        if (t == null) return const SizedBox.shrink();
        return Positioned(
          left: 24,
          right: 24,
          bottom: bottom + MediaQuery.paddingOf(context).bottom,
          child: IgnorePointer(
            child: Center(
              child: Appear(
                key: ValueKey(t.id),
                pop: true,
                child: Semantics(
                  liveRegion: true,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(6, 6, 20, 6),
                    decoration: BoxDecoration(
                      color: c.isDark ? WjColors.lilac : WjColors.night,
                      borderRadius: BorderRadius.circular(999),
                      boxShadow: c.lift,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                            color: WjColors.lilac.withValues(alpha: .9),
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.bottomCenter,
                          child: Ojo(pose: t.pose, size: 34, shadow: false),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            t.text,
                            style: WjText.label.copyWith(
                              color: c.isDark ? WjColors.night : Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Shows "Loading..." or the storage problem while the data layer isn't ready.
class DataGuard extends StatelessWidget {
  const DataGuard({super.key, required this.builder});
  final Widget Function(BuildContext context, AppModels models) builder;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final m = app.models;
    if (m != null) return builder(context, m);
    if (app.storageFailed) {
      return const EmptyState(
        title: 'Storage is having a nap',
        body:
            'WIJIT could not open its local storage. Restart the app. OJO can still peek in meanwhile.',
        pose: OjoPose.sleep,
      );
    }
    return Center(child: CircularProgressIndicator(color: context.wj.primary));
  }
}
