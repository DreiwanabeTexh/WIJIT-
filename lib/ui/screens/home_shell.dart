import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../app/app_controller.dart';
import '../theme/wj_theme.dart';
import '../widgets/ojo.dart';
import '../widgets/wj_widgets.dart';
import 'notes_timers_screen.dart';
import 'queue_screen.dart';
import 'reminders_screen.dart';
import 'sanctuary_screen.dart';
import 'settings_screen.dart';

const _nav = [
  (LucideIcons.house, 'Home'),
  (LucideIcons.bellRing, 'Reminders'),
  (LucideIcons.notebookPen, 'Notes & Timers'),
  (LucideIcons.inbox, 'Queue'),
  (LucideIcons.settings, 'Settings'),
];

/// The five main tabs with the design's bottom navigation.
class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final c = context.wj;
    final waiting = waitingCount(app);
    return Stack(
      children: [
        Column(
          children: [
            Expanded(
              child: IndexedStack(
                index: app.tab,
                children: const [
                  SanctuaryScreen(),
                  RemindersScreen(),
                  NotesTimersScreen(),
                  QueueScreen(),
                  SettingsScreen(),
                ],
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                color: c.surface.withValues(alpha: .95),
                border: Border(top: BorderSide(color: c.line)),
              ),
              child: SafeArea(
                top: false,
                child: SizedBox(
                  height: 80,
                  child: Row(
                    children: [
                      for (var i = 0; i < _nav.length; i++)
                        Expanded(
                          child: _NavItem(
                            icon: _nav[i].$1,
                            label: _nav[i].$2,
                            active: app.tab == i,
                            badge: i == 3 ? waiting : 0,
                            onTap: () => app.goTab(i),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const ToastLayer(bottom: 120),
      ],
    );
  }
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

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.badge,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final bool active;
  final int badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.wj;
    return Semantics(
      selected: active,
      button: true,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 56,
              height: 32,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 56,
                    height: 32,
                    decoration: BoxDecoration(
                      color: active ? c.tint2 : Colors.transparent,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      icon,
                      size: 21,
                      color: active ? c.onTint : c.ink2,
                    ),
                  ),
                  if (badge > 0)
                    Positioned(
                      right: -2,
                      top: -4,
                      child: CountBadge(count: badge, ring: c.surface),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  fontFamily: WjFonts.sans,
                  fontFamilyFallback: WjFonts.sansFallback,
                  fontSize: 12.5,
                  height: 16 / 12.5,
                  fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                  color: active ? c.ink : c.ink2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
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
