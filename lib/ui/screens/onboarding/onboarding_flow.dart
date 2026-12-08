import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/app_controller.dart';
import '../../app/format.dart';
import '../../app/reminder_drafts.dart';
import '../../app/reminder_types.dart';
import '../../onboarding/permission_view_model.dart';
import '../../theme/wj_theme.dart';
import '../../widgets/confetti.dart';
import '../../widgets/ojo.dart';
import '../../widgets/ojo_puppet.dart';
import '../../widgets/speech_bubble.dart';
import '../../widgets/wj_widgets.dart';
import '../home_shell.dart';
import 'profile_screen.dart';

const _choices = [
  WjType.water,
  WjType.stretch,
  WjType.screen,
  WjType.bedtime,
  WjType.meds,
  WjType.event,
];

/// First run: splash, profile, meet OJO, pick reminders, two permission
/// explainers (progressive, constitution VI), privacy, ready.
class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({super.key});

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  int _step = 0;

  void _to(int s) => setState(() => _step = s);

  Future<void> _finish({required bool keepRunning}) async {
    final app = AppScope.read(context);
    // Spec 011: opt-in, chosen on the last step after the overlay is allowed.
    if (keepRunning) await app.setBackground(true);
    final hub = app.models?.hub;
    if (hub != null) {
      for (final r in hub.quickReminders) {
        final t = typeForKind(r.kind);
        if (t != null && _choices.contains(t)) {
          final want = app.prefs.picked.contains(t);
          if (r.enabled != want) await hub.toggleQuickReminder(r.id, want);
        }
      }
      // A picked soft nudge with no reminder yet (screen time is not seeded):
      // create it with the first preset, so the pick does something.
      final have = {for (final r in hub.quickReminders) typeForKind(r.kind)};
      for (final t in app.prefs.picked) {
        if (!softTypes.contains(t) || have.contains(t)) continue;
        final first = intervalOptions[t]?.$2.first;
        await saveDraft(
          app,
          EditDraft(
            type: t,
            title: t.info.long,
            intervalMinutes: first == null ? 60 : chipMinutes(first),
          ),
        );
      }
    }
    app.goTab(0);
    app.prefs.update((p) => p.onboarded = true);
    // Meds and events need a name and a time, so they can't be made for you.
    final needDetails = app.prefs.picked
        .where((t) => t == WjType.meds || t == WjType.event)
        .map((t) => t.info.label.toLowerCase())
        .toList();
    if (needDetails.isNotEmpty) {
      app.showToast(
        'Add your ${needDetails.join(' and ')} in Reminders when you are ready.',
        OjoPose.wave,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    void skip() => _to(7);
    return Stack(
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: KeyedSubtree(
            key: ValueKey(_step),
            child: switch (_step) {
              0 => _Splash(next: () => _to(1)),
              1 => ProfileScreen(onDone: (_) => _to(2), onBack: () => _to(0)),
              2 => _Meet(next: () => _to(3), back: () => _to(1), skip: skip),
              3 => _Choose(next: () => _to(4), back: () => _to(2), skip: skip),
              4 => _PermScreen(
                kind: AppPermission.overlay,
                next: () => _to(5),
                back: () => _to(3),
              ),
              5 => _PermScreen(
                kind: AppPermission.usageAccess,
                next: () => _to(6),
                back: () => _to(4),
              ),
              6 => _Privacy(next: () => _to(7), back: () => _to(5)),
              _ => _Ready(finish: _finish, back: () => _to(6)),
            },
          ),
        ),
        const ToastLayer(bottom: 110),
      ],
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress(this.step);
  final int step;

  @override
  Widget build(BuildContext context) {
    final c = context.wj;
    return Semantics(
      label: 'Step $step of 5',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 1; i <= 5; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 500),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: i == step ? 24 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: i == step
                    ? c.primary
                    : (i < step ? c.primary.withValues(alpha: .6) : c.tint2),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
        ],
      ),
    );
  }
}

/// Step frame: back, progress dots, skip; scrolling body; pinned footer.
class _Frame extends StatelessWidget {
  const _Frame({
    required this.step,
    required this.children,
    required this.footer,
    this.onBack,
    this.onSkip,
  });
  final int step;
  final List<Widget> children;
  final Widget footer;
  final VoidCallback? onBack, onSkip;

  @override
  Widget build(BuildContext context) {
    final c = context.wj;
    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 56,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    SizedBox(
                      width: 72,
                      child: onBack == null
                          ? null
                          : Align(
                              alignment: Alignment.centerLeft,
                              child: WjIconButton(
                                icon: LucideIcons.arrowLeft,
                                label: 'Back',
                                onPressed: onBack,
                              ),
                            ),
                    ),
                    Expanded(child: Center(child: _Progress(step))),
                    SizedBox(
                      width: 72,
                      child: onSkip == null
                          ? null
                          : TextButton(
                              onPressed: onSkip,
                              child: Text(
                                'Skip',
                                style: WjText.label.copyWith(color: c.ink2),
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                children: [
                  Appear(slide: true, child: Column(children: children)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
              child: footer,
            ),
          ],
        ),
      ),
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash({required this.next});
  final VoidCallback next;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: WjColors.purple,
      body: Stack(
        children: [
          Positioned(
            right: -96,
            top: -64,
            child: Blob(
              color: WjColors.lavender.withValues(alpha: .4),
              size: 320,
            ),
          ),
          Positioned(
            left: -96,
            bottom: 160,
            child: Blob(
              color: WjColors.lilac.withValues(alpha: .25),
              size: 288,
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  children: [
                    const Appear(
                      pop: true,
                      child: Wordmark(white: true, height: 104),
                    ),
                    const SizedBox(height: 20),
                    Appear(
                      delay: const Duration(milliseconds: 200),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 280),
                        child: Text(
                          'A little companion for your reminders.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: WjFonts.sans,
                            fontFamilyFallback: WjFonts.sansFallback,
                            fontSize: 21,
                            height: 26 / 21,
                            fontWeight: FontWeight.w500,
                            color: Colors.white.withValues(alpha: .9),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                    Appear(
                      delay: const Duration(milliseconds: 420),
                      child: WjButton(
                        label: 'Get started',
                        variant: WjButtonVariant.white,
                        size: WjButtonSize.lg,
                        trailing: LucideIcons.arrowRight,
                        onPressed: next,
                      ),
                    ),
                    const SizedBox(height: 120),
                  ],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  PeekIn(
                    delay: const Duration(milliseconds: 600),
                    duration: const Duration(milliseconds: 900),
                    child: const Stack(
                      clipBehavior: Clip.none,
                      children: [
                        SizedBox.expand(),
                        PeekingOjo(pose: OjoPose.curious, scale: 1.25),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 98,
                    bottom: 132 + MediaQuery.paddingOf(context).bottom * 0,
                    child: Appear(
                      pop: true,
                      delay: const Duration(milliseconds: 1300),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned(
                            left: 16,
                            bottom: -6,
                            child: Transform.rotate(
                              angle: .785,
                              child: Container(
                                width: 16,
                                height: 16,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: WjColors.light.lift,
                            ),
                            child: Text(
                              'Psst! Down here.',
                              style: WjText.label.copyWith(
                                color: WjColors.night,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Meet extends StatelessWidget {
  const _Meet({required this.next, required this.back, required this.skip});
  final VoidCallback next, back, skip;

  @override
  Widget build(BuildContext context) {
    final c = context.wj;
    const feats = [
      (
        LucideIcons.cornerRightDown,
        'Peeks from the corner',
        'A tiny hello over any app, then I scoot away.',
      ),
      (
        LucideIcons.mousePointerClick,
        'Never steals your focus',
        'No full-screen popups. One tap, or just ignore me.',
      ),
      (
        LucideIcons.gamepad2,
        'Waits while you game',
        'I save soft nudges for after your match.',
      ),
    ];
    return _Frame(
      step: 1,
      onBack: back,
      onSkip: skip,
      footer: WjButton(
        label: 'Nice to meet you, OJO',
        full: true,
        size: WjButtonSize.lg,
        onPressed: next,
      ),
      children: [
        const SizedBox(height: 8),
        Container(
          width: 236,
          height: 236,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [c.tint2, c.tint],
            ),
          ),
          child: const OjoPuppet(pose: OjoPose.wave, size: 196),
        ),
        const SizedBox(height: 20),
        Text("Hi, I'm OJO!", style: WjText.display.copyWith(color: c.ink)),
        const SizedBox(height: 8),
        Text(
          "I peek in from a corner with a tiny reminder, then I get out of your way.",
          textAlign: TextAlign.center,
          style: WjText.body.copyWith(color: c.ink2),
        ),
        const SizedBox(height: 24),
        for (final (icon, t, d) in feats)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: WjCard(
              radius: 20,
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  IconBadge(icon: icon),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t,
                          style: WjText.label.copyWith(
                            fontSize: 16,
                            color: c.ink,
                          ),
                        ),
                        Text(d, style: WjText.caption.copyWith(color: c.ink2)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Choose extends StatelessWidget {
  const _Choose({required this.next, required this.back, required this.skip});
  final VoidCallback next, back, skip;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final c = context.wj;
    final picked = app.prefs.picked;
    return _Frame(
      step: 2,
      onBack: back,
      onSkip: skip,
      footer: WjButton(
        label: 'Continue${picked.isEmpty ? '' : ' with ${picked.length}'}',
        full: true,
        size: WjButtonSize.lg,
        onPressed: picked.isEmpty ? null : next,
      ),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'What should I help you with?',
                    style: WjText.titleLg.copyWith(color: c.ink),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Pick what you want help with, or start without any. You can add reminders later.',
                    style: WjText.body.copyWith(color: c.ink2),
                  ),
                ],
              ),
            ),
            const OjoPuppet(pose: OjoPose.curious, size: 84),
          ],
        ),
        const SizedBox(height: 20),
        GridView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          // Fixed height, not an aspect ratio: large system font sizes need the room.
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            mainAxisExtent: 168,
          ),
          children: [
            for (final t in _choices)
              Builder(
                builder: (context) {
                  final on = picked.contains(t);
                  return Semantics(
                    selected: on,
                    button: true,
                    label: t.info.label,
                    child: PressScale(
                      scale: .98,
                      onTap: () => app.prefs.setPicked(
                        on
                            ? picked.where((x) => x != t).toList()
                            : [...picked, t],
                      ),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: on ? c.tint2 : c.surface,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: on ? null : c.soft,
                          border: Border.all(
                            color: on ? c.primary : c.line,
                            width: on ? 2 : 1,
                          ),
                        ),
                        child: Stack(
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                IconBadge(
                                  icon: t.info.icon,
                                  tone: on ? BadgeTone.primary : BadgeTone.tint,
                                ),
                                const Spacer(),
                                Text(
                                  t.info.label,
                                  style: WjText.subhead.copyWith(
                                    fontSize: 17,
                                    color: c.ink,
                                  ),
                                ),
                                Text(
                                  t.info.blurb,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: WjText.caption.copyWith(color: c.ink2),
                                ),
                              ],
                            ),
                            Positioned(
                              right: 0,
                              top: 0,
                              child: AnimatedScale(
                                duration: const Duration(milliseconds: 300),
                                scale: on ? 1 : .9,
                                child: Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: on ? c.primary : null,
                                    shape: BoxShape.circle,
                                    border: on
                                        ? null
                                        : Border.all(
                                            color: c.ink3.withValues(alpha: .4),
                                            width: 2,
                                          ),
                                  ),
                                  child: on
                                      ? Icon(
                                          LucideIcons.check,
                                          size: 16,
                                          color: c.onPrimary,
                                        )
                                      : null,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _MiniPhone extends StatelessWidget {
  const _MiniPhone({required this.child, this.landscape = false});
  final Widget child;
  final bool landscape;

  @override
  Widget build(BuildContext context) {
    final c = context.wj;
    return Container(
      width: landscape ? 300 : 188,
      height: landscape ? 168 : 260,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1A22),
        borderRadius: BorderRadius.circular(30),
        boxShadow: c.lift,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: ColoredBox(color: c.surface, child: child),
      ),
    );
  }
}

/// One permission explainer. "Allow" opens the real Android setting; coming
/// back re-checks it (PermissionViewModel.onResumed) and shows "Granted".
class _PermScreen extends StatelessWidget {
  const _PermScreen({
    required this.kind,
    required this.next,
    required this.back,
  });
  final AppPermission kind;
  final VoidCallback next, back;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final c = context.wj;
    final overlay = kind == AppPermission.overlay;
    final granted = overlay
        ? app.permissions.overlayGranted
        : app.permissions.usageGranted;
    final bullets = overlay
        ? const [
            (LucideIcons.cornerRightDown, 'A tiny window, only in the corner'),
            (LucideIcons.mousePointerClick, 'Your taps always go to your app'),
            (LucideIcons.timer, 'I scoot away after 8 to 12 seconds'),
          ]
        : const [
            (LucideIcons.eyeOff, 'I see app names, never what is inside'),
            (LucideIcons.gamepad2, 'Soft nudges wait until you are done'),
            (LucideIcons.handHeart, 'Meds and alarms still get through'),
          ];
    Future<void> allow() async {
      app.permissions.explain(kind);
      await app.permissions.confirm();
      if (app.permissions.requestFailed) {
        app.showToast('Could not open that setting.', OjoPose.curious);
      }
    }

    return _Frame(
      step: overlay ? 3 : 4,
      onBack: back,
      onSkip: next,
      footer: granted
          ? WjButton(
              label: 'Next',
              full: true,
              size: WjButtonSize.lg,
              trailing: LucideIcons.arrowRight,
              onPressed: next,
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                WjButton(
                  label: overlay ? 'Allow peeking' : 'Allow usage access',
                  icon: overlay ? LucideIcons.layers : LucideIcons.gamepad2,
                  full: true,
                  size: WjButtonSize.lg,
                  onPressed: allow,
                ),
                const SizedBox(height: 4),
                WjButton(
                  label: 'Not now',
                  full: true,
                  variant: WjButtonVariant.ghost,
                  onPressed: next,
                ),
              ],
            ),
      children: [
        Container(
          height: overlay ? 276 : 250,
          width: double.infinity,
          margin: const EdgeInsets.only(top: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [c.tint, c.tint.withValues(alpha: 0)],
            ),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (overlay)
                _MiniPhone(
                  child: Stack(
                    children: [
                      const _SkeletonApp(),
                      PeekIn(
                        key: ValueKey(granted),
                        delay: const Duration(milliseconds: 300),
                        duration: const Duration(milliseconds: 800),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            const SizedBox(width: 176, height: 248),
                            PeekingOjo(
                              pose: granted ? OjoPose.wave : OjoPose.curious,
                              scale: .6,
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        left: 44,
                        bottom: 72,
                        child: Transform.scale(
                          scale: .62,
                          alignment: Alignment.bottomLeft,
                          child: Theme(
                            data: buildWjTheme(WjColors.light),
                            // Fits the mini phone (Transform.scale does not shrink layout).
                            child: SpeechBubble(
                              width: 196,
                              text: 'Had some water lately?',
                              actionLabel: 'Done',
                              tapped: granted,
                              reply: 'Yay! Thank you!',
                              onAction: () {},
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else ...[
                _MiniPhone(
                  landscape: true,
                  child: Stack(
                    children: [
                      Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFFFFB38A),
                              Color(0xFFF58AA0),
                              Color(0xFF8F7CFF),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        height: 48,
                        child: Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: [Color(0xFF4BB46F), Color(0xFF79D18A)],
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 130,
                        top: 56,
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFCF5C),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: .5),
                              width: 4,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 12,
                        top: 10,
                        child: Row(
                          children: [
                            for (var i = 0; i < 3; i++)
                              Container(
                                width: 12,
                                height: 12,
                                margin: const EdgeInsets.only(right: 6),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: .9),
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  right: 24,
                  bottom: 24,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(bottom: 40),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: c.surface,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: c.soft,
                        ),
                        child: Text(
                          "Shh, I'll wait",
                          style: WjText.caption.copyWith(
                            fontWeight: FontWeight.w600,
                            color: c.ink,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const OjoPuppet(pose: OjoPose.sleep, size: 92),
                    ],
                  ),
                ),
              ],
              if (granted)
                const Positioned(
                  right: 20,
                  top: 20,
                  child: Appear(
                    pop: true,
                    child: StatusPill(
                      label: 'Granted',
                      icon: LucideIcons.check,
                      tone: PillTone.primary,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Align(
          alignment: Alignment.centerLeft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                overlay ? 'PERMISSION 1 OF 2' : 'PERMISSION 2 OF 2',
                style: WjText.overline.copyWith(color: c.primary),
              ),
              const SizedBox(height: 4),
              Text(
                overlay ? 'Can I peek in?' : "Can I tell when you're gaming?",
                style: WjText.titleLg.copyWith(color: c.ink),
              ),
              const SizedBox(height: 8),
              Text.rich(
                overlay
                    ? TextSpan(
                        children: [
                          TextSpan(
                            text: 'Display over other apps',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: c.ink,
                            ),
                          ),
                          const TextSpan(
                            text:
                                " lets me peek while you use other apps. Without it, I can't peek over other apps.",
                          ),
                        ],
                      )
                    : TextSpan(
                        children: [
                          TextSpan(
                            text: 'Usage access',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: c.ink,
                            ),
                          ),
                          const TextSpan(
                            text:
                                ' tells me which app is open so I can wait while you play. Without it, I might peek during a game.',
                          ),
                        ],
                      ),
                style: WjText.body.copyWith(color: c.ink2),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        for (final (icon, t) in bullets)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(16),
                boxShadow: c.soft,
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: c.tint,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, size: 18, color: c.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(t, style: WjText.label.copyWith(color: c.ink)),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _SkeletonApp extends StatelessWidget {
  const _SkeletonApp();

  @override
  Widget build(BuildContext context) {
    final c = context.wj;
    Widget bar(double w) => Container(
      width: w,
      height: 10,
      decoration: BoxDecoration(
        color: c.surface2,
        borderRadius: BorderRadius.circular(5),
      ),
    );
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: c.tint2,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              bar(80),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            height: 96,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: const LinearGradient(
                colors: [Color(0xFFEFE9FB), Color(0xFFD9C9F7)],
              ),
            ),
          ),
          const SizedBox(height: 10),
          bar(128),
          const SizedBox(height: 10),
          bar(96),
        ],
      ),
    );
  }
}

class _Privacy extends StatelessWidget {
  const _Privacy({required this.next, required this.back});
  final VoidCallback next, back;

  @override
  Widget build(BuildContext context) {
    final c = context.wj;
    return _Frame(
      step: 5,
      onBack: back,
      footer: WjButton(
        label: 'Sounds good',
        full: true,
        size: WjButtonSize.lg,
        onPressed: next,
      ),
      children: [
        const SizedBox(height: 8),
        SizedBox(
          width: 220,
          height: 220,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [c.tint2, c.tint],
                  ),
                ),
              ),
              const OjoPuppet(pose: OjoPose.neutral, size: 176),
              Positioned(
                right: 8,
                bottom: 12,
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: c.primary,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: c.lift,
                  ),
                  child: Icon(
                    LucideIcons.shieldCheck,
                    size: 32,
                    color: c.onPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text('YOUR PRIVACY', style: WjText.overline.copyWith(color: c.primary)),
        const SizedBox(height: 4),
        Text(
          'Everything stays on your phone',
          textAlign: TextAlign.center,
          style: WjText.titleLg.copyWith(color: c.ink),
        ),
        const SizedBox(height: 8),
        Text(
          'Your reminders and notes stay here. Uninstalling WIJIT removes its local data.',
          textAlign: TextAlign.center,
          style: WjText.body.copyWith(color: c.ink2),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            for (final (icon, t) in const [
              (LucideIcons.hardDrive, '100% local'),
              (LucideIcons.wifiOff, 'No internet'),
              (LucideIcons.userX, 'No account'),
            ])
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: c.soft,
                    ),
                    child: Column(
                      children: [
                        IconBadge(icon: icon, size: 44),
                        const SizedBox(height: 8),
                        Text(
                          t,
                          textAlign: TextAlign.center,
                          style: WjText.label.copyWith(
                            fontSize: 14.5,
                            color: c.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _Ready extends StatefulWidget {
  const _Ready({required this.finish, required this.back});
  final Future<void> Function({required bool keepRunning}) finish;
  final VoidCallback back;

  @override
  State<_Ready> createState() => _ReadyState();
}

class _ReadyState extends State<_Ready> {
  /// "Keep OJO running" (spec 011), on by default here because without it OJO
  /// can only peek while the app is open. Offered only once peeking is allowed.
  bool _keep = true;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final c = context.wj;
    final canPeek = app.permissions.overlayGranted;
    final back = widget.back;
    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 56,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    WjIconButton(
                      icon: LucideIcons.arrowLeft,
                      label: 'Back',
                      onPressed: back,
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                child: Appear(
                  child: Column(
                    children: [
                      SizedBox(
                        width: 260,
                        height: 260,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Positioned.fill(
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [c.tint2, c.tint],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const Confetti(),
                            const OjoPuppet(
                              pose: OjoPose.wave,
                              size: 210,
                              bounceKey: 'ready',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        "You're all set!",
                        style: WjText.display.copyWith(color: c.ink),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        canPeek
                            ? 'You can adjust your reminders anytime.'
                            : 'You can turn on peeks later in Settings.',
                        textAlign: TextAlign.center,
                        style: WjText.body.copyWith(color: c.ink2),
                      ),
                      const SizedBox(height: 24),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final t in app.prefs.picked)
                            Container(
                              height: 40,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              decoration: BoxDecoration(
                                color: c.surface,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: c.soft,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(t.info.icon, size: 16, color: c.primary),
                                  const SizedBox(width: 6),
                                  Text(
                                    t.info.label,
                                    style: WjText.label.copyWith(
                                      fontSize: 14.5,
                                      color: c.ink2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      if (canPeek) ...[
                        const SizedBox(height: 20),
                        WjListTile(
                          leading: const IconBadge(
                            icon: LucideIcons.shieldCheck,
                            size: 40,
                          ),
                          title: 'Keep OJO running',
                          subtitle:
                              'Leave this on for peeks after you close WIJIT. Turn it off to pause peeks outside the app.',
                          trailing: WjToggle(
                            on: _keep,
                            label: 'Keep OJO running after setup',
                            onChanged: (v) => setState(() => _keep = v),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: WjButton(
                label: "Let's go",
                icon: LucideIcons.sparkles,
                full: true,
                size: WjButtonSize.lg,
                onPressed: () => widget.finish(keepRunning: canPeek && _keep),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
