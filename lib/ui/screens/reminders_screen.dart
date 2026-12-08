import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../app/app_controller.dart';
import '../app/format.dart';
import '../app/reminder_drafts.dart';
import '../app/reminder_types.dart';
import '../theme/wj_theme.dart';
import '../widgets/wj_widgets.dart';
import 'add_reminder_screen.dart';
import 'home_shell.dart';
import 'reminder_editor.dart';

/// Reminders: wellness nudges and the firm schedule.
class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  bool _schedule = false;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final c = context.wj;
    final m = app.models;
    final active = m == null
        ? 0
        : m.hub.quickReminders.where((r) => r.enabled).length +
              m.alarms.alarms.where((r) => r.enabled).length +
              m.meds.medications.where((r) => r.enabled).length +
              m.events.events.where((r) => r.enabled).length;
    return SafeArea(
      bottom: false,
      child: Stack(
        children: [
          Column(
            children: [
              WjAppBar(
                title: 'Reminders',
                subtitle: '$active active · OJO is on it',
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: WjSegmented<bool>(
                  value: _schedule,
                  options: const [
                    (false, 'Wellness Nudges'),
                    (true, 'Schedule'),
                  ],
                  onChanged: (v) => setState(() => _schedule = v),
                ),
              ),
              Expanded(
                child: DataGuard(
                  builder: (context, m) => ListView(
                    key: ValueKey(_schedule),
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 112),
                    children: [
                      Appear(
                        child: Padding(
                          padding: const EdgeInsets.only(left: 4, bottom: 12),
                          child: Text(
                            _schedule
                                ? 'Firm reminders at set times. These still get through the Gaming Gate.'
                                : 'Soft nudges. Tap one to change timing, message or pose.',
                            style: WjText.caption.copyWith(color: c.ink3),
                          ),
                        ),
                      ),
                      if (!_schedule)
                        Appear(child: _wellness(context, app))
                      else ...[
                        _group(context, app, WjType.alarm, 'Alarms', [
                          for (final a in m.alarms.alarms)
                            EditDraft.fromReminder(a, app.prefs),
                        ]),
                        _group(context, app, WjType.meds, 'Medications', [
                          for (final x in m.meds.medications)
                            EditDraft.fromMed(x),
                        ]),
                        _group(
                          context,
                          app,
                          WjType.event,
                          'Events & schedules',
                          [
                            for (final e in m.events.events.where(
                              (e) => !e.isBirthday,
                            ))
                              EditDraft.fromEvent(e),
                          ],
                        ),
                        _group(context, app, WjType.birthday, 'Birthdays', [
                          for (final e in m.events.events.where(
                            (e) => e.isBirthday,
                          ))
                            EditDraft.fromEvent(e),
                        ]),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            right: 16,
            bottom: 16,
            child: WjButton(
              label: 'Add reminder',
              icon: LucideIcons.plus,
              size: WjButtonSize.lg,
              radius: 22,
              onPressed: app.models == null
                  ? null
                  : () => Navigator.of(
                      context,
                    ).push(wjRoute(const AddReminderScreen())),
            ),
          ),
        ],
      ),
    );
  }

  Widget _wellness(BuildContext context, AppController app) {
    final c = context.wj;
    final soft = app.models!.hub.quickReminders
        .where((r) => typeForKind(r.kind)?.info.soft ?? false)
        .toList();
    if (soft.isEmpty) {
      return const EmptyState(
        title: 'No wellness nudges',
        body: 'Add one and OJO will peek in gently.',
      );
    }
    return WjCard(
      child: CardRows(
        children: [
          for (final r in soft)
            Builder(
              builder: (context) {
                final d = EditDraft.fromReminder(r, app.prefs);
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => showEditSheet(context, d),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: r.enabled ? c.tint : c.surface2,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(
                                  d.type.info.icon,
                                  size: 19,
                                  color: r.enabled ? c.primary : c.ink3,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      r.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: WjText.label.copyWith(
                                        fontSize: 16,
                                        color: r.enabled ? c.ink : c.ink3,
                                      ),
                                    ),
                                    Text(
                                      r.enabled ? d.summary : 'Paused',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: WjText.caption.copyWith(
                                        color: c.ink2,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      WjToggle(
                        on: r.enabled,
                        label: '${r.title} enabled',
                        onChanged: (v) => setDraftEnabled(app, d, v),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _group(
    BuildContext context,
    AppController app,
    WjType type,
    String title,
    List<EditDraft> items,
  ) {
    final c = context.wj;
    return Appear(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 8),
              child: Row(
                children: [
                  Icon(type.info.icon, size: 17, color: c.primary),
                  const SizedBox(width: 8),
                  Text(
                    title,
                    style: WjText.subhead.copyWith(fontSize: 17, color: c.ink),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${items.length}',
                    style: WjText.caption.copyWith(color: c.ink3),
                  ),
                ],
              ),
            ),
            WjCard(
              child: items.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Nothing here yet.',
                              style: WjText.caption.copyWith(color: c.ink2),
                            ),
                          ),
                          WjButton(
                            label: 'Add',
                            size: WjButtonSize.sm,
                            variant: WjButtonVariant.tonal,
                            icon: LucideIcons.plus,
                            onPressed: () => Navigator.of(
                              context,
                            ).push(wjRoute(AddReminderScreen(preset: type))),
                          ),
                        ],
                      ),
                    )
                  : CardRows(
                      children: [
                        for (final d in items) _scheduleRow(context, app, d),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _scheduleRow(BuildContext context, AppController app, EditDraft d) {
    final c = context.wj;
    final birthday = d.type == WjType.birthday;
    final parts = fmtTime(d.time).split(' ');
    final sub = switch (d.type) {
      WjType.meds => [
        fmtDays(d.days.isEmpty ? {1, 2, 3, 4, 5, 6, 7} : d.days),
        if (d.dosage.isNotEmpty) d.dosage,
      ].join(' · '),
      WjType.event => fmtDate(d.date),
      WjType.birthday => 'Every year',
      _ => fmtDays(d.days),
    };
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: d.enabled ? 1 : .6,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: Row(
          children: [
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => showEditSheet(context, d),
                child: Row(
                  children: [
                    SizedBox(
                      width: 82,
                      child: birthday
                          ? Text(
                              fmtDate(d.date),
                              style: TextStyle(
                                fontFamily: WjFonts.display,
                                fontSize: 20,
                                height: 28 / 20,
                                color: c.ink,
                              ),
                            )
                          : Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: parts[0],
                                    style: TextStyle(
                                      fontFamily: WjFonts.display,
                                      fontSize: 26,
                                      height: 28 / 26,
                                      color: c.ink,
                                    ),
                                  ),
                                  TextSpan(
                                    text: ' ${parts[1]}',
                                    style: WjText.caption.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: c.ink2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            d.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: WjText.label.copyWith(color: c.ink),
                          ),
                          Text(
                            sub,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: WjText.caption.copyWith(color: c.ink2),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            WjToggle(
              on: d.enabled,
              label: '${d.title} enabled',
              onChanged: (v) => setDraftEnabled(app, d, v),
            ),
          ],
        ),
      ),
    );
  }
}

/// Slide-in page transition (`anim-slide-in`).
Route<T> wjRoute<T>(Widget page) => PageRouteBuilder<T>(
  transitionDuration: const Duration(milliseconds: 360),
  reverseTransitionDuration: const Duration(milliseconds: 260),
  pageBuilder: (_, _, _) => page,
  transitionsBuilder: (_, a, _, child) {
    final t = CurvedAnimation(parent: a, curve: WjCurves.screenIn);
    return FadeTransition(
      opacity: t,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(.07, 0),
          end: Offset.zero,
        ).animate(t),
        child: child,
      ),
    );
  },
);
