import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../platform/nudge_settings.dart';
import '../../platform/overlay_request.dart';
import '../app/app_controller.dart';
import '../app/reminder_types.dart';
import '../app/sample_data.dart';
import '../onboarding/permission_view_model.dart';
import '../theme/wj_theme.dart';
import '../widgets/ojo.dart';
import '../widgets/ojo_puppet.dart';
import '../widgets/ojo_puppet_motion.dart';
import '../widgets/peek_composition.dart';
import '../widgets/wj_widgets.dart';
import 'onboarding/profile_screen.dart';
import 'quiet_apps_screen.dart';
import 'home_shell.dart';
import 'reminders_screen.dart';

/// The three Settings sections (also the drawer's Settings links).
enum SettingsSection { peek, permissions, general }

/// Settings: make OJO yours. Opened from the drawer as its own page.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, this.initial = SettingsSection.peek});

  final SettingsSection initial;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late SettingsSection _tab = widget.initial;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          WjAppBar(
            title: 'Settings',
            subtitle: 'Make OJO yours',
            onBack: () => Navigator.of(context).maybePop(),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: WjSegmented<SettingsSection>(
              value: _tab,
              options: const [
                (SettingsSection.peek, 'OJO & peek'),
                (SettingsSection.permissions, 'Permissions'),
                (SettingsSection.general, 'General'),
              ],
              onChanged: (v) => setState(() => _tab = v),
            ),
          ),
          Expanded(
            child: ListView(
              key: ValueKey(_tab),
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
              children: [
                Appear(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: switch (_tab) {
                      SettingsSection.peek => const [
                        _PeekSection(),
                        SizedBox(height: 24),
                        _PersonalitySection(),
                      ],
                      SettingsSection.permissions => const [
                        _PermissionsSection(),
                      ],
                      SettingsSection.general => const [_GeneralSection()],
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Settings as a pushed page: its own Scaffold, plus the toast layer so
/// "Test a peek" and friends can still answer.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, this.initial = SettingsSection.peek});
  final SettingsSection initial;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.wj.bg,
    body: Stack(
      children: [
        SettingsScreen(initial: initial),
        const ToastLayer(bottom: 24),
      ],
    ),
  );
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.child);
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [SectionLabel(title, top: 0), child],
  );
}

class _PeekSection extends StatelessWidget {
  const _PeekSection();

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final c = context.wj;
    final hub = app.models?.hub;
    final settings = hub?.settings;
    final left = app.corner == OverlayCorner.bottomLeft;
    final retract = settings?.retractSeconds ?? 10;
    return _Section(
      'The peek',
      WjCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Overlay position',
                        style: WjText.label.copyWith(
                          fontSize: 16,
                          color: c.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Where OJO peeks in from.',
                        style: WjText.caption.copyWith(color: c.ink2),
                      ),
                      const SizedBox(height: 12),
                      for (final corner in OverlayCorner.values)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _CornerButton(
                            label: corner == OverlayCorner.bottomLeft
                                ? 'Bottom-left'
                                : 'Bottom-right',
                            selected: app.corner == corner,
                            onTap: hub == null
                                ? null
                                : () => hub.updateSettings(
                                    settings!.copyWith(overlayCorner: corner),
                                  ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                _PositionPreview(
                  left: left,
                  tone: app.prefs.tone,
                  blocked: !app.permissions.canShowOverlay,
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Auto-retract after',
                        style: WjText.label.copyWith(
                          fontSize: 16,
                          color: c.ink,
                        ),
                      ),
                      Text(
                        'If you ignore OJO, it scoots away.',
                        style: WjText.caption.copyWith(color: c.ink2),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: c.tint,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    '${retract}s',
                    style: TextStyle(
                      fontFamily: WjFonts.display,
                      fontSize: 20,
                      color: c.primary,
                    ),
                  ),
                ),
              ],
            ),
            WjSlider(
              label: 'Auto-retract seconds',
              value: retract.toDouble(),
              min: 8,
              max: 12,
              divisions: 4,
              onChanged: (v) => hub?.updateSettings(
                settings!.copyWith(retractSeconds: v.round()),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (var s = 8; s <= 12; s++)
                    Text(
                      '${s}s',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: c.ink3,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            WjButton(
              label: 'Test a peek',
              icon: LucideIcons.play,
              full: true,
              variant: WjButtonVariant.secondary,
              onPressed: () async {
                final err = await app.testPeek(WjType.water);
                app.showToast(
                  err ?? 'OJO is peeking in now.',
                  err == null ? OjoPose.wave : OjoPose.curious,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _CornerButton extends StatelessWidget {
  const _CornerButton({
    required this.label,
    required this.selected,
    this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.wj;
    return Semantics(
      selected: selected,
      button: true,
      child: PressScale(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: selected ? c.primary : c.surface2,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: selected ? c.onPrimary.withValues(alpha: .2) : null,
                  shape: BoxShape.circle,
                  border: selected
                      ? null
                      : Border.all(
                          color: c.ink3.withValues(alpha: .4),
                          width: 2,
                        ),
                ),
                child: selected
                    ? Icon(LucideIcons.check, size: 14, color: c.onPrimary)
                    : null,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  style: WjText.label.copyWith(
                    fontSize: 15,
                    color: selected ? c.onPrimary : c.ink2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// What the peek preview says while OJO can't show over other apps.
const peekBlockedLine = "I can't peek yet. Check Permissions?";

class _PositionPreview extends StatelessWidget {
  const _PositionPreview({
    required this.left,
    required this.tone,
    this.blocked = false,
  });
  final bool left;
  final OjoTone tone;

  /// "Display over other apps" is off: OJO is sad (his own problem, never the
  /// user's fault) and points to Permissions.
  final bool blocked;

  /// The mini phone shows the real peek (see [PeekComposition]) at this scale.
  static const _scale = .42;

  @override
  Widget build(BuildContext context) {
    final c = context.wj;
    return Container(
      width: 132,
      height: 208,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1A22),
        borderRadius: BorderRadius.circular(24),
        boxShadow: c.soft,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(19),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.white, Color(0xFFE6DCFA)],
            ),
          ),
          child: Stack(
            key: ValueKey(left),
            children: [
              Opacity(
                opacity: .7,
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _bar(56, 8),
                      const SizedBox(height: 6),
                      Container(
                        height: 56,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: .7),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      const SizedBox(height: 6),
                      _bar(64, 8),
                      const SizedBox(height: 6),
                      _bar(40, 8),
                    ],
                  ),
                ),
              ),
              // The same composition the real overlay draws, scaled down.
              Positioned(
                bottom: 0,
                left: left ? 0 : null,
                right: left ? null : 0,
                width: PeekComposition.width * _scale,
                height: PeekComposition.height * _scale,
                child: FittedBox(
                  alignment: left
                      ? Alignment.bottomLeft
                      : Alignment.bottomRight,
                  child: Theme(
                    data: buildWjTheme(WjColors.light),
                    child: PeekPlayer(
                      pose: OjoPose.curious,
                      left: left,
                      face: blocked ? PuppetFace.sad : null,
                      text: blocked
                          ? peekBlockedLine
                          : WjType.water.info.lines[tone]!,
                      actionLabel: WjType.water.info.pill,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bar(double w, double h) => Container(
    width: w,
    height: h,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(h),
    ),
  );
}

class _PersonalitySection extends StatelessWidget {
  const _PersonalitySection();

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final c = context.wj;
    final tone = app.prefs.tone;
    final pose = switch (tone) {
      OjoTone.chill => OjoPose.neutral,
      OjoTone.minimal => OjoPose.curious,
      OjoTone.cheerful => OjoPose.wave,
    };
    return _Section(
      'OJO personality',
      WjCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            WjSegmented<OjoTone>(
              value: tone,
              options: const [
                (OjoTone.cheerful, 'Cheerful'),
                (OjoTone.chill, 'Chill'),
                (OjoTone.minimal, 'Minimal'),
              ],
              onChanged: (v) => app.prefs.update((p) => p.tone = v),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'OJO chats',
                        style: WjText.label.copyWith(
                          fontSize: 16,
                          color: c.ink,
                        ),
                      ),
                      Text(
                        'Little jokes and check-ins between reminders.',
                        style: WjText.caption.copyWith(color: c.ink2),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            WjSegmented<ChatFrequency>(
              value: app.prefs.chats,
              options: const [
                (ChatFrequency.off, 'Off'),
                (ChatFrequency.sometimes, 'Sometimes'),
                (ChatFrequency.often, 'Often'),
              ],
              onChanged: (v) => app.prefs.update((p) => p.chats = v),
            ),
            const SizedBox(height: 12),
            WjButton(
              label: 'Try a chat',
              icon: LucideIcons.messageCircle,
              full: true,
              variant: WjButtonVariant.secondary,
              onPressed: () async {
                final err = await app.testChat();
                app.showToast(
                  err ?? 'OJO is peeking in now.',
                  err == null ? OjoPose.wave : OjoPose.curious,
                );
              },
            ),
            const SizedBox(height: 16),
            Text(
              'Peek spots',
              style: WjText.label.copyWith(fontSize: 16, color: c.ink),
            ),
            Text(
              'Where OJO shows up: just the corner, or all over.',
              style: WjText.caption.copyWith(color: c.ink2),
            ),
            const SizedBox(height: 12),
            WjSegmented<SpotsMode>(
              value: app.prefs.spots,
              options: const [
                (SpotsMode.corner, 'Corner only'),
                (SpotsMode.mix, 'Mix it up'),
              ],
              onChanged: (v) => app.prefs.update((p) => p.spots = v),
            ),
            const SizedBox(height: 12),
            Text(
              'Try a move',
              style: WjText.label.copyWith(fontSize: 16, color: c.ink),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (label, stage) in const [
                  ('Edge', 'edge'),
                  ('Top', 'top'),
                  ('Bottom', 'bottom'),
                  ('Sneaky', 'sneak'),
                  ('Walk', 'walk'),
                  ('Run', 'run'),
                  ('Trip', 'trip'),
                ])
                  WjChip(
                    label: label,
                    onTap: () async {
                      final err = await app.testMove(stage);
                      app.showToast(
                        err ?? 'OJO is on the move now.',
                        err == null ? OjoPose.wave : OjoPose.curious,
                      );
                    },
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                OjoPuppet(pose: pose, size: 72, bounceKey: tone),
                const SizedBox(width: 8),
                Expanded(
                  child: Appear(
                    key: ValueKey(tone),
                    pop: true,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: c.tint,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(20),
                          topRight: Radius.circular(20),
                          bottomRight: Radius.circular(20),
                          bottomLeft: Radius.circular(6),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '“${WjType.water.info.lines[tone]}”',
                            style: WjText.label.copyWith(color: c.ink),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '“${WjType.stretch.info.lines[tone]}”',
                            style: WjText.caption.copyWith(color: c.ink2),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Plain-language reason shown before any system settings screen opens (constitution VI).
const permissionCopy = <AppPermission, (String, String, String, IconData)>{
  AppPermission.overlay: (
    'Display over other apps',
    'So OJO can peek in',
    'It lets me pop up in a small corner of your screen. Your taps always go to your app, and I scoot away after 8 to 12 seconds. I never read what is on screen.',
    LucideIcons.layers,
  ),
  AppPermission.usageAccess: (
    'Usage access',
    'So OJO knows when you game',
    'It shows me which app is open, so I can stay quiet during games, fullscreen videos and calls. I see app names, never what is inside, and nothing leaves your phone.',
    LucideIcons.gamepad2,
  ),
  AppPermission.notifications: (
    'Notifications',
    'Backup for firm reminders',
    'Lets the small "OJO is keeping watch" notice show while background mode is on.',
    LucideIcons.bell,
  ),
};

/// Explanation sheet, then the system settings screen. Never asks without explaining first.
Future<void> askPermission(BuildContext context, AppPermission p) async {
  final app = AppScope.read(context);
  final (title, _, body, icon) = permissionCopy[p]!;
  final go = await showWjSheet<bool>(
    context,
    title: title,
    builder: (ctx) {
      final c = ctx.wj;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconBadge(icon: icon, tone: BadgeTone.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(body, style: WjText.body.copyWith(color: c.ink2)),
              ),
            ],
          ),
          const SizedBox(height: 24),
          WjButton(
            label: 'Continue to Android settings',
            full: true,
            size: WjButtonSize.lg,
            onPressed: () => Navigator.pop(ctx, true),
          ),
          const SizedBox(height: 4),
          WjButton(
            label: 'Not now',
            full: true,
            variant: WjButtonVariant.ghost,
            onPressed: () => Navigator.pop(ctx, false),
          ),
        ],
      );
    },
  );
  if (go == true) {
    app.permissions.explain(p);
    await app.permissions.confirm();
    if (app.permissions.requestFailed && context.mounted) {
      app.showToast('Could not open that setting.', OjoPose.curious);
    }
  }
}

class _PermissionsSection extends StatelessWidget {
  const _PermissionsSection();

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final perms = app.permissions;
    final granted = {
      AppPermission.overlay: perms.overlayGranted,
      AppPermission.usageAccess: perms.usageGranted,
      AppPermission.notifications: perms.notificationsGranted,
    };
    return _Section(
      'Permissions',
      WjCard(
        child: CardRows(
          children: [
            for (final p in AppPermission.values)
              WjListTile(
                leading: IconBadge(icon: permissionCopy[p]!.$4, size: 40),
                title: permissionCopy[p]!.$1,
                subtitle: permissionCopy[p]!.$2,
                onTap: granted[p]! ? null : () => askPermission(context, p),
                trailing: granted[p]!
                    ? const StatusPill(
                        label: 'Granted',
                        icon: LucideIcons.check,
                      )
                    : const StatusPill(
                        label: 'Needed · Allow',
                        tone: PillTone.cream,
                      ),
              ),
            WjListTile(
              leading: const IconBadge(icon: LucideIcons.alarmClock, size: 40),
              title: 'Alarms & reminders',
              subtitle: 'Exact timing for meds and alarms',
              trailing: const StatusPill(
                label: 'Granted',
                icon: LucideIcons.check,
              ),
            ),
            WjListTile(
              leading: const IconBadge(icon: LucideIcons.shieldCheck, size: 40),
              title: 'Keep OJO running',
              subtitle:
                  'So OJO can peek in after you close the app. A small notice shows while it is on.',
              trailing: WjToggle(
                on: app.background,
                label: 'Keep OJO running in the background',
                onChanged: (v) async {
                  final ok = await app.setBackground(v);
                  if (!ok) {
                    app.showToast(
                      v
                          ? 'Could not start background mode.'
                          : 'Could not stop it.',
                      OjoPose.curious,
                    );
                  }
                },
              ),
            ),
            if (app.background)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Text(
                  'Some phones (like TECNO, Infinix, Xiaomi, Oppo or Vivo) stop apps after a restart. '
                  'If OJO goes quiet after one, open WIJIT once, or allow Auto-start and no battery '
                  'limits for WIJIT in your phone settings.',
                  style: WjText.caption.copyWith(color: context.wj.ink3),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _GeneralSection extends StatelessWidget {
  const _GeneralSection();

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final c = context.wj;
    final name = app.prefs.profileName;
    final vm = app.models?.quietApps;
    final quiet = (vm != null && vm.allApps.isNotEmpty)
        ? vm.selectedCount
        : (app.models?.hub.quietApps.length ?? 0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Section(
          'Profile',
          WjCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  alignment: name == null
                      ? Alignment.bottomCenter
                      : Alignment.center,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: c.tint2,
                    shape: BoxShape.circle,
                  ),
                  child: name == null
                      ? const Ojo(
                          pose: OjoPose.curious,
                          size: 40,
                          shadow: false,
                        )
                      : Text(
                          name.characters.first.toUpperCase(),
                          style: TextStyle(
                            fontFamily: WjFonts.display,
                            fontSize: 22,
                            color: c.onTint,
                          ),
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name ?? 'Guest',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: WjText.label.copyWith(
                          fontSize: 16,
                          color: c.ink,
                        ),
                      ),
                      Text(
                        name == null
                            ? 'No profile. Everything stays local.'
                            : 'Saved on this phone only',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: WjText.caption.copyWith(color: c.ink2),
                      ),
                    ],
                  ),
                ),
                if (name != null)
                  WjButton(
                    label: 'Sign out',
                    size: WjButtonSize.sm,
                    variant: WjButtonVariant.ghost,
                    onPressed: () =>
                        app.prefs.update((p) => p.profileName = null),
                  )
                else
                  WjButton(
                    label: 'Set up',
                    size: WjButtonSize.sm,
                    variant: WjButtonVariant.tonal,
                    onPressed: () => Navigator.of(context).push(
                      wjRoute(
                        ProfileScreen(onDone: (ctx) => Navigator.pop(ctx)),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        _Section(
          'Focus & appearance',
          WjCard(
            child: CardRows(
              children: [
                WjListTile(
                  leading: const IconBadge(
                    icon: LucideIcons.gamepad2,
                    size: 40,
                  ),
                  title: 'Quiet Apps',
                  subtitle:
                      'Gaming Gate ${app.prefs.gate ? 'on' : 'off'} · $quiet quiet app${quiet == 1 ? '' : 's'}',
                  onTap: () async {
                    await Navigator.of(
                      context,
                    ).push(wjRoute(const QuietAppsScreen()));
                    await app.models?.hub.refresh();
                  },
                  trailing: Icon(
                    LucideIcons.chevronRight,
                    size: 20,
                    color: c.ink3,
                  ),
                ),
                WjListTile(
                  leading: const IconBadge(icon: LucideIcons.moon, size: 40),
                  title: 'Dark mode',
                  subtitle: 'Deep purple, easy on the eyes',
                  trailing: WjToggle(
                    on: app.prefs.dark,
                    label: 'Dark mode',
                    onChanged: (v) => app.prefs.update((p) => p.dark = v),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(20),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: WjColors.purple,
            borderRadius: BorderRadius.circular(24),
            boxShadow: c.soft,
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                right: -40,
                top: -40,
                child: Blob(
                  color: WjColors.lavender.withValues(alpha: .3),
                  size: 144,
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: .15),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          LucideIcons.shieldCheck,
                          size: 24,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '100% local, zero data leaves your device.',
                              style: WjText.title.copyWith(color: Colors.white),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'No cloud, no tracking, no accounts. Reminders, notes and app detection live only on this phone.',
                              style: WjText.caption.copyWith(
                                color: Colors.white.withValues(alpha: .8),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final (icon, t) in [
                        (LucideIcons.hardDrive, 'On-device'),
                        (LucideIcons.smartphone, 'No tracking'),
                        (LucideIcons.sparkles, 'No ads'),
                      ])
                        Container(
                          height: 32,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: .15),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(icon, size: 14, color: Colors.white),
                              const SizedBox(width: 6),
                              Text(
                                t,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _Section(
          'About',
          WjCard(
            child: CardRows(
              children: [
                WjListTile(
                  leading: const AppIconImage(size: 40),
                  title: 'WIJIT',
                  subtitle: 'Version 1.0.0 · Beta',
                  trailing: Icon(LucideIcons.info, size: 20, color: c.ink3),
                ),
                WjListTile(
                  leading: const IconBadge(
                    icon: LucideIcons.refreshCcw,
                    size: 40,
                  ),
                  title: 'Replay onboarding',
                  subtitle: 'Meet OJO again',
                  onTap: () => app.prefs.update((p) => p.onboarded = false),
                  trailing: Icon(
                    LucideIcons.chevronRight,
                    size: 20,
                    color: c.ink3,
                  ),
                ),
                WjListTile(
                  leading: const IconBadge(
                    icon: LucideIcons.sparkles,
                    size: 40,
                  ),
                  title: 'Fill with sample data',
                  subtitle: 'Meds, alarms, notes and events for a demo',
                  onTap: () async {
                    final added = await fillSampleData(app, DateTime.now());
                    app.showToast(
                      added == 0
                          ? 'The samples are already here.'
                          : 'Added $added samples. Look around!',
                      OjoPose.wave,
                    );
                  },
                  trailing: Icon(LucideIcons.plus, size: 20, color: c.ink3),
                ),
                const WjListTile(
                  leading: IconBadge(icon: LucideIcons.timer, size: 40),
                  title: 'Made with care',
                  subtitle: 'No guilt, just gentle nudges',
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
