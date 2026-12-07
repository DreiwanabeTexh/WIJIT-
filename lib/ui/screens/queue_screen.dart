import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../data/models/deferred_nudge.dart';
import '../app/app_controller.dart';
import '../app/format.dart';
import '../app/reminder_types.dart';
import '../theme/wj_theme.dart';
import '../widgets/ojo.dart';
import '../widgets/wj_widgets.dart';
import 'home_shell.dart';

String reasonKey(SuppressionReason r) => switch (r) {
  SuppressionReason.game || SuppressionReason.quietApp => 'game',
  SuppressionReason.fullscreenVideo => 'video',
  SuppressionReason.call => 'call',
  SuppressionReason.dnd => 'dnd',
};

/// Queue: soft nudges held by the Gaming Gate (spec 006).
class QueueScreen extends StatelessWidget {
  const QueueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          const WjAppBar(
            title: 'Queue',
            subtitle: 'Held by the Gaming Gate. Nothing was lost.',
          ),
          Expanded(
            child: DataGuard(builder: (context, m) => const _QueueBody()),
          ),
        ],
      ),
    );
  }
}

class _QueueBody extends StatelessWidget {
  const _QueueBody();

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final c = context.wj;
    final hub = app.models!.hub;
    final now = app.clock.now();
    final all = hub.deferredQueue;
    final snoozed = all
        .where((n) => app.prefs.snoozedUntil(n.id)?.isAfter(now) ?? false)
        .toList();
    final waiting = all.where((n) => !snoozed.contains(n)).toList();
    if (all.isEmpty) {
      return const SingleChildScrollView(
        padding: EdgeInsets.only(top: 40),
        child: EmptyState(
          title: 'Nothing waiting. Nice and quiet.',
          body:
              'Nudges that arrive while you game, watch or talk will rest here until you are free.',
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      children: [
        if (waiting.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${waiting.length} waiting',
                    style: WjText.subhead.copyWith(color: c.ink),
                  ),
                ),
                WjButton(
                  label: 'Mark all done',
                  size: WjButtonSize.sm,
                  variant: WjButtonVariant.ghost,
                  onPressed: () async {
                    for (final n in waiting) {
                      await hub.dismissDeferred(n.id);
                    }
                    app.showToast('All caught up. Nice!', OjoPose.wave);
                  },
                ),
              ],
            ),
          ),
        for (final n in waiting) _QueueCard(key: ValueKey(n.id), n: n),
        if (snoozed.isNotEmpty) ...[
          const SectionLabel('Snoozed', top: 16),
          WjCard(
            child: CardRows(
              children: [
                for (final n in snoozed)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                    child: Row(
                      children: [
                        IconBadge(
                          icon: _typeOf(app, n).info.icon,
                          size: 40,
                          tone: BadgeTone.cream,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                n.title,
                                style: WjText.label.copyWith(color: c.ink),
                              ),
                              Text(
                                'Back at ${fmtTime(minutesOf(app.prefs.snoozedUntil(n.id)!))}',
                                style: WjText.caption.copyWith(color: c.ink2),
                              ),
                            ],
                          ),
                        ),
                        WjButton(
                          label: 'Undo',
                          size: WjButtonSize.sm,
                          variant: WjButtonVariant.ghost,
                          onPressed: () => app.prefs.snooze(n.id, null),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

WjType _typeOf(AppController app, DeferredNudge n) {
  final m = app.models!;
  final r = [
    ...m.hub.quickReminders,
    ...m.alarms.alarms,
  ].where((r) => r.id == n.reminderId).firstOrNull;
  return (r == null ? null : typeForKind(r.kind)) ?? WjType.water;
}

class _QueueCard extends StatefulWidget {
  const _QueueCard({super.key, required this.n});
  final DeferredNudge n;

  @override
  State<_QueueCard> createState() => _QueueCardState();
}

class _QueueCardState extends State<_QueueCard> {
  bool _leaving = false;

  Future<void> _remove(AppController app, String toast, OjoPose pose) async {
    setState(() => _leaving = true);
    await Future<void>.delayed(const Duration(milliseconds: 320));
    await app.models!.hub.dismissDeferred(widget.n.id);
    app.showToast(toast, pose);
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final c = context.wj;
    final n = widget.n;
    final now = app.clock.now();
    final type = _typeOf(app, n);
    final reason = gateReasons[reasonKey(n.reason)]!;
    final fresh = now.difference(n.queuedAt).inMinutes < 30;
    return AnimatedSize(
      duration: const Duration(milliseconds: 300),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 300),
        opacity: _leaving ? 0 : 1,
        child: _leaving
            ? const SizedBox(width: double.infinity)
            : WjCard(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        IconBadge(icon: type.info.icon),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      n.title,
                                      style: WjText.subhead.copyWith(
                                        fontSize: 17,
                                        color: c.ink,
                                      ),
                                    ),
                                  ),
                                  if (fresh) ...[
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 1,
                                      ),
                                      decoration: BoxDecoration(
                                        color: c.primary,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        'New',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: c.onPrimary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Icon(
                                    LucideIcons.clock,
                                    size: 13,
                                    color: c.ink2,
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      'Was due ${fmtTime(minutesOf(n.queuedAt))} · ${agoLabel(n.queuedAt, now)}',
                                      style: WjText.caption.copyWith(
                                        color: c.ink2,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (n.message.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(
                        '“${n.message}”',
                        style: WjText.caption.copyWith(color: c.ink2),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(reason.icon, size: 13, color: c.ink3),
                        const SizedBox(width: 6),
                        Text(
                          'Suppressed: ${reason.label}',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: c.ink3,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 4,
                      children: [
                        WjButton(
                          label: 'Done',
                          icon: LucideIcons.check,
                          onPressed: () =>
                              _remove(app, 'Nice! Marked done.', OjoPose.wave),
                        ),
                        WjButton(
                          label: 'Snooze',
                          variant: WjButtonVariant.ghost,
                          onPressed: () {
                            app.prefs.snooze(
                              n.id,
                              now.add(const Duration(minutes: 15)),
                            );
                            app.showToast(
                              "I'll remind you in a bit!",
                              OjoPose.curious,
                            );
                          },
                        ),
                        WjButton(
                          label: 'Dismiss',
                          variant: WjButtonVariant.ghost,
                          foreground: c.ink2,
                          onPressed: () => _remove(
                            app,
                            'Dismissed. No worries.',
                            OjoPose.neutral,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
