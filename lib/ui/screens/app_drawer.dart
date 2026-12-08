import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../app/app_controller.dart';
import '../app/reminder_types.dart';
import '../theme/wj_theme.dart';
import '../widgets/ojo.dart';
import '../widgets/wj_widgets.dart';
import 'add_reminder_screen.dart';
import 'home_shell.dart';
import 'quiet_apps_screen.dart';
import 'reminders_screen.dart';

/// The slide-in side menu (`Scaffold.drawer`).
///
/// Course structure: Scaffold -> drawer -> Drawer -> ListView -> DrawerHeader
/// and ListTile items. Every tile closes the drawer with Navigator.pop(context).
class WjDrawer extends StatelessWidget {
  const WjDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final c = context.wj;
    final waiting = waitingCount(app);

    ListTile tabTile(int index, IconData icon, String title, {int badge = 0}) =>
        ListTile(
          leading: Icon(icon),
          title: Text(title),
          selected: app.tab == index,
          trailing: badge > 0
              ? CountBadge(count: badge, ring: c.surface)
              : null,
          onTap: () {
            Navigator.pop(context);
            app.goTab(index);
          },
        );

    return Drawer(
      backgroundColor: c.surface,
      child: ListTileTheme(
        iconColor: c.ink2,
        textColor: c.ink,
        selectedColor: c.onTint,
        selectedTileColor: c.tint2,
        shape: const StadiumBorder(),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.fromLTRB(20, 16, 16, 0),
              decoration: BoxDecoration(color: c.tint),
              child: _DrawerHeaderContent(app: app),
            ),
            _Group(
              children: [
                tabTile(0, LucideIcons.house, 'Home'),
                tabTile(1, LucideIcons.bellRing, 'Reminders'),
                tabTile(2, LucideIcons.notebookPen, 'Notes & Timers'),
                tabTile(3, LucideIcons.inbox, 'Queue', badge: waiting),
                tabTile(4, LucideIcons.settings, 'Settings'),
              ],
            ),
            const Divider(indent: 20, endIndent: 20, height: 24),
            _Group(
              children: [
                ListTile(
                  leading: const Icon(LucideIcons.plus),
                  title: const Text('Add a reminder'),
                  enabled: app.models != null,
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.of(
                      context,
                    ).push(wjRoute(const AddReminderScreen()));
                  },
                ),
                ListTile(
                  leading: const Icon(LucideIcons.gamepad2),
                  title: const Text('Quiet apps'),
                  subtitle: const Text('Where OJO never peeks'),
                  enabled: app.models != null,
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.of(
                      context,
                    ).push(wjRoute(const QuietAppsScreen()));
                  },
                ),
                ListTile(
                  leading: const Icon(LucideIcons.play),
                  title: const Text('Test a peek'),
                  subtitle: const Text('See OJO over your other apps'),
                  onTap: () async {
                    Navigator.pop(context);
                    final err = await app.testPeek(WjType.water);
                    app.showToast(
                      err ??
                          'OJO is peeking in. Switch to another app to see it.',
                      err == null ? OjoPose.wave : OjoPose.curious,
                    );
                  },
                ),
                SwitchListTile(
                  secondary: Icon(
                    app.prefs.dark ? LucideIcons.moon : LucideIcons.sun,
                  ),
                  title: const Text('Dark mode'),
                  value: app.prefs.dark,
                  onChanged: (v) => app.prefs.update((p) => p.dark = v),
                ),
              ],
            ),
            const Divider(indent: 20, endIndent: 20, height: 24),
            _Group(
              children: [
                AboutListTile(
                  icon: const Icon(LucideIcons.shieldCheck),
                  applicationName: 'WIJIT',
                  applicationVersion: '1.0.0',
                  applicationIcon: const Ojo(
                    pose: OjoPose.wave,
                    size: 56,
                    shadow: false,
                  ),
                  applicationLegalese: 'Team KHABoRg · App Dev Final Project',
                  aboutBoxChildren: [
                    const SizedBox(height: 16),
                    Text(
                      'Everything stays on this phone: no account, no '
                      'internet, no tracking. OJO checks which app is open '
                      'only to stay quiet while you play or watch.',
                      style: WjText.caption.copyWith(color: c.ink2),
                    ),
                  ],
                  child: const Text('About & privacy'),
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

/// Side padding so the selected pill doesn't touch the drawer edges.
class _Group extends StatelessWidget {
  const _Group({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    child: Column(children: children),
  );
}

class _DrawerHeaderContent extends StatelessWidget {
  const _DrawerHeaderContent({required this.app});
  final AppController app;

  @override
  Widget build(BuildContext context) {
    final c = context.wj;
    final name = app.prefs.profileName;
    final peeking = app.permissions.canShowOverlay;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Wordmark(height: 22),
                const SizedBox(height: 8),
                Text(
                  name == null || name.isEmpty ? 'Hi there!' : 'Hi, $name!',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: WjText.title.copyWith(color: c.ink),
                ),
                const SizedBox(height: 2),
                Text(
                  peeking ? 'OJO is keeping watch' : 'Peeking is off for now',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: WjText.caption.copyWith(color: c.ink2),
                ),
              ],
            ),
          ),
        ),
        Ojo(
          pose: peeking ? OjoPose.wave : OjoPose.sleep,
          size: 84,
          shadow: false,
        ),
      ],
    );
  }
}
