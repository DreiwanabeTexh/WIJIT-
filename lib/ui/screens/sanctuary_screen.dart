import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../data/models/reminder.dart';
import '../../domain/ojo_dialogue.dart';
import '../app/app_controller.dart';
import '../app/format.dart';
import '../app/reminder_types.dart';
import '../app/today.dart';
import '../theme/wj_theme.dart';
import '../widgets/emote_burst.dart';
import '../widgets/ojo.dart';
import '../widgets/ojo_puppet.dart';
import '../widgets/ojo_puppet_motion.dart';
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

/// The hero greeting and OJO's pose by time of day: awake and happy in the
/// morning, talking through the afternoon, sleepy from the evening on. The
/// afternoon line is one of Dev 2's real water lines.
final _greet = <TimeOfDayPart, (String, String, OjoPose)>{
  TimeOfDayPart.morning: (
    'Good morning, {n}!',
    'Fresh start. Fresh glass of water?',
    OjoPose.wave,
  ),
  TimeOfDayPart.afternoon: (
    'Afternoon, {n}!',
    OjoDialogue.dayLines[ReminderKind.water]!.first,
    OjoPose.talk,
  ),
  TimeOfDayPart.evening: (
    'Evening, {n}!',
    'Time to slow down a little.',
    OjoPose.sleep,
  ),
  TimeOfDayPart.night: (
    'Still up, {n}?',
    'I am getting sleepy... are you?',
    OjoPose.sleep,
  ),
};

/// One reaction per tap on the Home OJO, in Dev 2's Taglish (D37 in
/// docs/roles/dev2-notes.md), each 40 characters or fewer. The third part is
/// the emote he pops beside his hand (an `EmoteBurst` name), if any.
const _reactions = <(OjoPose, String, String?)>[
  (OjoPose.wave, 'Boop! Hello, gerl! 👋', 'sparkles'),
  (OjoPose.curious, 'Ooh, may chika ka ba? 👀', null),
  (OjoPose.talk, 'Psst! Kape na naman? Tubig! 💦', null),
  (OjoPose.shh, 'Shh... nagtatago tayo sa bashers. 🥷', null),
  (OjoPose.neutral, 'Always here for you, bes. 💛', 'heart'),
  (OjoPose.sleep, 'Zzz... five more minutes, please. 😴', null),
];

/// What OJO says when he is poked too fast (D37, D40): playful, never a guilt trip.
const _pokedLines = [
  'Hoy! Hindi ako stress ball! 😤',
  'Hmph! Gentle taps lang po, baby.',
  'Sige, poke pa. Gising na ako! 😾',
  'Hala, personal space please! 🙈',
  'Stawp poking! Nakikiliti ako, hihi 🤭',
];

/// Taps closer together than this count as one burst of poking.
const _pokeGap = Duration(milliseconds: 320);

/// This many quick pokes in a row make OJO grumpy for [_grumpyFor].
const _pokesToGrumpy = 5;
const _grumpyFor = Duration(milliseconds: 2600);

/// Sanctuary: the home hub (spec 007).
class SanctuaryScreen extends StatelessWidget {
  const SanctuaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          const WjAppBar(logo: true),
          Expanded(
            child: ListView(
              // Room so the last Today row can scroll clear of the FAB.
              padding: const EdgeInsets.only(bottom: 96),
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

  /// Quick pokes in the current burst, and how many times he went grumpy.
  int _burst = 0, _grumps = 0;
  bool _grumpy = false;
  Timer? _burstEnd, _calmDown;

  void _poke() {
    if (_grumpy) return;
    _burstEnd?.cancel();
    _burstEnd = Timer(_pokeGap, () => _burst = 0);
    setState(() {
      _taps++;
      if (++_burst < _pokesToGrumpy) return;
      _burst = 0;
      _grumpy = true;
      _grumps++;
      _calmDown = Timer(_grumpyFor, () {
        if (mounted) setState(() => _grumpy = false);
      });
    });
  }

  @override
  void dispose() {
    _burstEnd?.cancel();
    _calmDown?.cancel();
    super.dispose();
  }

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
    final line = _grumpy
        ? _pokedLines[(_grumps - 1) % _pokedLines.length]
        : r?.$2 ?? g.$2;
    // Grumpy pokes get no emote.
    final emote = _grumpy ? null : r?.$3;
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
        builder: (context, box) {
          // OJO is the star: waist-up, his legs hidden behind the card's bottom
          // edge, as big as the width allows (320 dp -> 190, 412 dp -> 244).
          // The words get what is left beside his figure.
          final size = (box.maxWidth * .66).clamp(190.0, 244.0);
          final figure = size * _figureShare;
          final leftWidth = (box.maxWidth - figure - 40).clamp(120.0, 260.0);
          final fontSize = leftWidth < 140 ? 22.0 : 24.0;
          // A longer reaction line makes the card grow; it eases instead of
          // jumping.
          return AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            alignment: Alignment.topCenter,
            child: Stack(
              children: [
                Positioned(
                  right: -20,
                  bottom: -size * .3,
                  child: Blob(
                    color: WjColors.lavender.withValues(alpha: .3),
                    size: size * .9,
                    width: size * 1.1,
                  ),
                ),
                // Its height follows the words; never shorter than OJO's visible
                // part, so he is never squeezed. Short words sit in the middle.
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
                  child: Container(
                    constraints: BoxConstraints(
                      minHeight: size * _visibleShare - 34,
                    ),
                    alignment: Alignment.centerLeft,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(icon, size: 14, color: c.primary),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                label.toUpperCase(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: WjText.overline.copyWith(
                                  color: c.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: leftWidth),
                          // A headline: it grows with the text size setting, but
                          // not so far that a name no longer fits beside OJO.
                          child: MediaQuery.withClampedTextScaling(
                            maxScaleFactor: 1.15,
                            child: Text(
                              hello,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: WjText.title.copyWith(
                                fontSize: fontSize,
                                height: 28 / 24,
                                color: c.ink,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Appear(
                          key: ValueKey(line),
                          pop: true,
                          child: _HeroBubble(text: line, maxWidth: leftWidth),
                        ),
                      ],
                    ),
                  ),
                ),
                // Only OJO's figure is the tap target, not the empty corners of
                // his picture, which reach over the words.
                Positioned(
                  right: 12 - (size - figure) / 2,
                  bottom: -size * (1 - _visibleShare),
                  width: size,
                  height: size,
                  child: Align(
                    child: Semantics(
                      button: true,
                      label: 'Tap OJO',
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: _poke,
                        child: SizedBox(
                          width: figure + 8,
                          height: size,
                          child: OverflowBox(
                            maxWidth: size,
                            // The front-facing puppet: it blinks, breathes and
                            // gestures without ever swapping whole drawings; a
                            // tap makes it hop and smile, a burst of pokes
                            // makes it grumpy for a moment.
                            child: OjoPuppet(
                              pose: pose,
                              size: size,
                              bounceKey: _taps,
                              face: _grumpy ? PuppetFace.grumpy : null,
                              zzz: pose == OjoPose.sleep,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // His emote pops up by his hand (the left edge of his
                // figure), above the words' bubble row; it never takes taps.
                if (emote != null)
                  Positioned(
                    right: 12 + figure - 24,
                    bottom: size * .3,
                    child: EmoteBurstPlayer(emote: emote, playKey: _taps),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// OJO's figure is this share of his picture's width, and the card shows this
/// share of its height (the legs stay behind the card's bottom edge).
const _figureShare = .615, _visibleShare = .86;

/// The greeting bubble. Its tail points right, at OJO.
class _HeroBubble extends StatelessWidget {
  const _HeroBubble({required this.text, required this.maxWidth});
  final String text;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final c = context.wj;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          constraints: BoxConstraints(maxWidth: maxWidth),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(18),
            boxShadow: c.soft,
          ),
          child: Text(
            text,
            style: WjText.label.copyWith(
              fontSize: 15,
              height: 20 / 15,
              color: c.ink,
            ),
          ),
        ),
        Positioned(
          right: -4,
          top: 18, // level with OJO's face
          child: Transform.rotate(
            angle: math.pi / 4,
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ),
      ],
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
              child: const Ojo(
                pose: OjoPose.sleep,
                size: 54,
                shadow: false,
                float: true,
              ),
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
                          // Held nudges wait quietly: OJO asks for hush.
                          child: const Ojo(
                            pose: OjoPose.shh,
                            size: 56,
                            shadow: false,
                            float: true,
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
