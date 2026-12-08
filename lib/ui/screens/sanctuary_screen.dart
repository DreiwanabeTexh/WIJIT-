import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../data/models/reminder.dart';
import '../app/app_controller.dart';
import '../app/format.dart';
import '../app/reminder_types.dart';
import '../app/today.dart';
import '../theme/wj_theme.dart';
import '../widgets/ojo.dart';
import '../widgets/quick_reminder_bar.dart';
import '../widgets/wj_widgets.dart';
import 'home_shell.dart';

const _weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const _greet = <TimeOfDayPart, (String, String, OjoPose)>{
  TimeOfDayPart.morning: (
    'Good morning, {n}!',
    'Fresh start. Fresh glass of water?',
    OjoPose.wave,
  ),
  TimeOfDayPart.afternoon: (
    'Afternoon, {n}!',
    'Had some water lately?',
    OjoPose.neutral,
  ),
  TimeOfDayPart.evening: (
    'Evening, {n}!',
    'Time to slow down a little.',
    OjoPose.neutral,
  ),
  TimeOfDayPart.night: (
    'Still up, {n}?',
    'I am getting sleepy... are you?',
    OjoPose.sleep,
  ),
};

const _reactions = [
  (OjoPose.wave, 'Hehe, hi there! Boop received.'),
  (OjoPose.curious, 'Ooh, what are we doing next?'),
  (OjoPose.neutral, 'I am right here if you need me.'),
  (OjoPose.sleep, 'Zzz... oh! I was resting my eyes.'),
];

/// Sanctuary: the home hub (spec 007).
class SanctuaryScreen extends StatelessWidget {
  const SanctuaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          WjAppBar(
            logo: true,
            actions: [
              WjIconButton(
                icon: LucideIcons.settings,
                label: 'Settings',
                onPressed: () => app.goTab(4),
              ),
            ],
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 32),
              children: const [
                Appear(child: _Hero()),
                SizedBox(height: 24),
                _DeferredCard(),
                SizedBox(height: 24),
                _QuickBar(),
                SizedBox(height: 24),
                _Today(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Hero extends StatefulWidget {
  const _Hero();
  @override
  State<_Hero> createState() => _HeroState();
}

class _HeroState extends State<_Hero> {
  int _taps = 0;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final c = context.wj;
    final now = app.clock.now();
    final part = partOfDay(now);
    final g = _greet[part]!;
    final name = app.prefs.profileName;
    final hello = name == null || name.isEmpty
        ? g.$1.replaceAll(', {n}', '')
        : g.$1.replaceAll('{n}', name);
    final r = _taps > 0 ? _reactions[(_taps - 1) % _reactions.length] : null;
    final pose = r?.$1 ?? g.$3;
    final line = r?.$2 ?? g.$2;
    final day = _weekdays[now.weekday - 1];
    final label = part == TimeOfDayPart.night
        ? 'Late $day'
        : '$day ${part.name}';
    final icon = switch (part) {
      TimeOfDayPart.morning => LucideIcons.sunrise,
      TimeOfDayPart.afternoon => LucideIcons.sun,
      TimeOfDayPart.evening => LucideIcons.sunset,
      TimeOfDayPart.night => LucideIcons.moon,
    };
    return Container(
      height: 208,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [c.tint2, c.tint, c.surface],
        ),
      ),
      child: LayoutBuilder(
        builder: (context, box) => Stack(
          children: [
            Positioned(
              right: -40,
              top: -48,
              child: Blob(
                color: Colors.white.withValues(alpha: c.isDark ? .05 : .5),
                size: 208,
              ),
            ),
            Positioned(
              right: 16,
              bottom: -80,
              child: Blob(
                color: WjColors.lavender.withValues(alpha: .35),
                size: 176,
                width: 256,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(icon, size: 14, color: c.primary),
                      const SizedBox(width: 6),
                      Text(
                        label.toUpperCase(),
                        style: WjText.overline.copyWith(color: c.primary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 220),
                    child: Text(
                      hello,
                      style: WjText.title.copyWith(
                        fontSize: 24,
                        height: 28 / 24,
                        color: c.ink,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Appear(
                    key: ValueKey(line),
                    pop: true,
                    child: Container(
                      constraints: BoxConstraints(
                        // Stop left of OJO's headphone: 360 dp -> 140, 412 dp -> 192.
                        maxWidth: (box.maxWidth - 188).clamp(136.0, 200.0),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: c.surface,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(18),
                          topRight: Radius.circular(18),
                          bottomLeft: Radius.circular(18),
                          bottomRight: Radius.circular(6),
                        ),
                        boxShadow: c.soft,
                      ),
                      child: Text(
                        line,
                        style: WjText.label.copyWith(
                          fontSize: 15,
                          height: 20 / 15,
                          color: c.ink,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              right: 4,
              bottom: 0,
              child: Semantics(
                button: true,
                label: 'Tap OJO',
                child: GestureDetector(
                  onTap: () => setState(() => _taps++),
                  child: Ojo(
                    pose: pose,
                    size: pose == OjoPose.sleep ? 150 : 164,
                    bounceKey: _taps,
                    float: true,
                    zzz: pose == OjoPose.sleep,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DeferredCard extends StatelessWidget {
  const _DeferredCard();

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final c = context.wj;
    final n = waitingCount(app);
    if (n == 0) {
      return WjCard(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
        onTap: () => app.goTab(3),
        child: Row(
          children: [
            Container(
              width: 64,
              height: 64,
              alignment: Alignment.bottomCenter,
              decoration: BoxDecoration(
                color: c.tint,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Ojo(pose: OjoPose.sleep, size: 54, shadow: false),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Nothing waiting. Nice and quiet.',
                    style: WjText.label.copyWith(fontSize: 16, color: c.ink),
                  ),
                  Text(
                    'Deferred queue is empty',
                    style: WjText.caption.copyWith(color: c.ink2),
                  ),
                ],
              ),
            ),
            Icon(LucideIcons.chevronRight, size: 20, color: c.ink3),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: PressScale(
        scale: .99,
        onTap: () => app.goTab(3),
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: WjColors.purple,
            borderRadius: BorderRadius.circular(24),
            boxShadow: c.lift,
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                right: -40,
                top: -50,
                child: Blob(
                  color: WjColors.lavender.withValues(alpha: .3),
                  size: 128,
                ),
              ),
              Row(
                children: [
                  SizedBox(
                    width: 64,
                    height: 64,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          alignment: Alignment.bottomCenter,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: .15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Ojo(
                            pose: OjoPose.sleep,
                            size: 56,
                            shadow: false,
                          ),
                        ),
                        Positioned(
                          right: -6,
                          top: -6,
                          child: Container(
                            constraints: const BoxConstraints(
                              minWidth: 24,
                              minHeight: 24,
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: WjColors.lilac,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '$n',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: WjColors.purpleDeep,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'DEFERRED QUEUE',
                          style: WjText.overline.copyWith(
                            color: WjColors.lilac,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$n reminder${n > 1 ? 's' : ''} waited quietly while you were busy.',
                          style: WjText.label.copyWith(
                            fontSize: 16,
                            height: 20 / 16,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    LucideIcons.chevronRight,
                    size: 20,
                    color: Colors.white.withValues(alpha: .7),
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

class _QuickBar extends StatelessWidget {
  const _QuickBar();

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final hub = app.models?.hub;
    if (hub == null) return const SizedBox.shrink();
    final c = context.wj;
    final items = [
      for (final t in softTypes)
        if (hub.quickReminders
                .where((r) => typeForKind(r.kind) == t)
                .firstOrNull
            case final Reminder r)
          QuickReminderItem(
            icon: t.info.icon,
            label: t.info.label,
            on: r.enabled,
            onTap: () {
              hub.toggleQuickReminder(r.id, !r.enabled);
              app.showToast(
                r.enabled
                    ? '${t.info.label} paused.'
                    : '${t.info.label} is on!',
                r.enabled ? OjoPose.neutral : OjoPose.wave,
              );
            },
          ),
    ];
    if (items.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 12),
            child: Text(
              'Quick reminders',
              style: WjText.subhead.copyWith(color: c.ink),
            ),
          ),
          QuickReminderBar(items: items),
        ],
      ),
    );
  }
}

class _Today extends StatelessWidget {
  const _Today();

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final m = app.models;
    if (m == null) return const SizedBox.shrink();
    final c = context.wj;
    final now = app.clock.now();
    final items = buildToday(
      now: now,
      reminders: m.hub.quickReminders + m.alarms.alarms,
      meds: m.meds.medications,
      events: m.events.events,
      prefs: app.prefs,
    );
    bool isDone(TodayItem t) {
      if (t.medId != null) {
        return m.meds.todayAdherence.takenDoseIndicesByMedId[t.medId]?.contains(
              t.doseIndex,
            ) ??
            false;
      }
      return app.prefs.isDone(now, t.key);
    }

    final done = items.where(isDone).length;
    final nextIdx = items.indexWhere((t) => !isDone(t));
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Today',
                        style: WjText.subhead.copyWith(color: c.ink),
                      ),
                      Text(
                        items.isEmpty
                            ? 'A free day. OJO approves.'
                            : '$done of ${items.length} done. Lovely pace.',
                        style: WjText.caption.copyWith(color: c.ink2),
                      ),
                    ],
                  ),
                ),
                if (items.isNotEmpty)
                  Container(
                    width: 96,
                    height: 8,
                    margin: const EdgeInsets.only(bottom: 4),
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: c.tint2,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: AnimatedFractionallySizedBox(
                        duration: const Duration(milliseconds: 500),
                        widthFactor: done / items.length,
                        child: Container(
                          decoration: BoxDecoration(
                            color: c.primary,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (items.isEmpty)
            WjCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Ojo(pose: OjoPose.curious, size: 56, shadow: false),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Add a reminder and it shows up here.',
                      style: WjText.caption.copyWith(color: c.ink2),
                    ),
                  ),
                ],
              ),
            )
          else
            WjCard(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: CardRows(
                children: [
                  for (var i = 0; i < items.length; i++)
                    _todayRow(
                      context,
                      app,
                      items[i],
                      isDone(items[i]),
                      i == nextIdx,
                      now,
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _todayRow(
    BuildContext context,
    AppController app,
    TodayItem t,
    bool done,
    bool next,
    DateTime now,
  ) {
    final c = context.wj;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 64),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            SizedBox(
              width: 66,
              child: Text(
                fmtTime(t.minutes),
                textAlign: TextAlign.right,
                style: WjText.caption.copyWith(
                  fontWeight: FontWeight.w600,
                  color: done ? c.ink3 : c.ink2,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: done ? c.surface2 : c.tint,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                t.type.info.icon,
                size: 19,
                color: done ? c.ink3 : c.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: WjText.label.copyWith(
                      color: done ? c.ink3 : c.ink,
                      decoration: done ? TextDecoration.lineThrough : null,
                      decorationColor: c.ink3.withValues(alpha: .5),
                    ),
                  ),
                  if (next)
                    Text(
                      'Up next',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: c.primary,
                      ),
                    ),
                ],
              ),
            ),
            Semantics(
              button: true,
              label: done ? 'Mark ${t.title} not done' : 'Mark ${t.title} done',
              child: InkResponse(
                radius: 24,
                onTap: () async {
                  final m = app.models!;
                  if (t.medId != null) {
                    if (!done) {
                      await m.meds.markDoseTaken(t.medId!, t.doseIndex!);
                    }
                  } else {
                    app.prefs.setDone(now, t.key, !done);
                  }
                  if (!done) {
                    app.showToast('Nice! One less thing.', OjoPose.wave);
                  }
                },
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: Icon(
                    done ? Icons.check_circle_rounded : Icons.circle_outlined,
                    size: done ? 28 : 26,
                    color: done ? c.primary : c.ink3,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
