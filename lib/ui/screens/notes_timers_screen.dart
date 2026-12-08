import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../data/models/note.dart';
import '../../data/models/timer_entry.dart';
import '../app/app_controller.dart';
import '../app/format.dart';
import '../app/reminder_drafts.dart';
import '../app/reminder_types.dart';
import '../app/ui_prefs.dart';
import '../theme/wj_theme.dart';
import '../widgets/ojo.dart';
import '../widgets/wj_widgets.dart';
import 'add_reminder_screen.dart';
import 'home_shell.dart';
import 'reminder_editor.dart';
import 'reminders_screen.dart';

enum _Tab { notes, timers, alarms }

Color noteColor(WjColors c, NoteTint t) => switch (t) {
  NoteTint.lav => c.tint2,
  NoteTint.lilac => c.tint,
  NoteTint.cream => c.surface,
};

/// Notes & Timers: little helpers, all local.
class NotesTimersScreen extends StatefulWidget {
  const NotesTimersScreen({super.key});

  @override
  State<NotesTimersScreen> createState() => _NotesTimersScreenState();
}

class _NotesTimersScreenState extends State<NotesTimersScreen> {
  _Tab _tab = _Tab.notes;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return SafeArea(
      bottom: false,
      child: Stack(
        children: [
          Column(
            children: [
              const WjAppBar(
                title: 'Notes & Timers',
                subtitle: 'Little helpers, all local',
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: WjSegmented<_Tab>(
                  value: _tab,
                  options: const [
                    (_Tab.notes, 'Notes'),
                    (_Tab.timers, 'Timers'),
                    (_Tab.alarms, 'Alarms'),
                  ],
                  onChanged: (v) => setState(() => _tab = v),
                ),
              ),
              Expanded(
                child: DataGuard(
                  builder: (context, m) => SingleChildScrollView(
                    key: ValueKey(_tab),
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 112),
                    child: Appear(
                      child: switch (_tab) {
                        _Tab.notes => const _NotesTab(),
                        _Tab.timers => const _TimersTab(),
                        _Tab.alarms => const _AlarmsTab(),
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (_tab == _Tab.notes &&
              app.models != null &&
              app.models!.notes.notes.isNotEmpty)
            Positioned(
              right: 16,
              bottom: 16,
              child: WjButton(
                label: 'New note',
                icon: LucideIcons.plus,
                size: WjButtonSize.lg,
                radius: 22,
                onPressed: () => Navigator.of(
                  context,
                ).push(wjRoute(const NoteEditorScreen())),
              ),
            ),
        ],
      ),
    );
  }
}

class _NotesTab extends StatelessWidget {
  const _NotesTab();

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final c = context.wj;
    final notes = app.models!.notes.notes;
    if (notes.isEmpty) {
      return EmptyState(
        title: 'No notes yet',
        body:
            'OJO is napping on a blank page. Jot something down and I will keep it safe.',
        action: WjButton(
          label: 'Write a note',
          icon: LucideIcons.plus,
          onPressed: () =>
              Navigator.of(context).push(wjRoute(const NoteEditorScreen())),
        ),
      );
    }
    final now = app.clock.now();
    final cols = [<Note>[], <Note>[]];
    for (var i = 0; i < notes.length; i++) {
      cols[i % 2].add(notes[i]);
    }
    Widget card(Note n) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: PressScale(
        onTap: () =>
            Navigator.of(context).push(wjRoute(NoteEditorScreen(note: n))),
        semanticLabel: n.title,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: noteColor(c, app.prefs.noteTint(n.id)),
            borderRadius: BorderRadius.circular(22),
            boxShadow: c.soft,
            border: Border.all(color: c.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      n.title.isEmpty ? 'Untitled' : n.title,
                      style: WjText.subhead.copyWith(
                        fontSize: 17,
                        color: c.ink,
                      ),
                    ),
                  ),
                  if (n.isPinned)
                    Icon(LucideIcons.pin, size: 14, color: c.primary),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                n.content,
                maxLines: 5,
                overflow: TextOverflow.ellipsis,
                style: WjText.caption.copyWith(color: c.ink2),
              ),
              const SizedBox(height: 12),
              Text(
                relativeDay(n.updatedAt, now),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: c.ink3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Column(children: [for (final n in cols[0]) card(n)])),
        const SizedBox(width: 10),
        Expanded(child: Column(children: [for (final n in cols[1]) card(n)])),
      ],
    );
  }
}

/// Progress ring (stroke on a tint track).
class Ring extends StatelessWidget {
  const Ring({super.key, required this.pct, this.size = 268, this.stroke = 16});
  final double pct, size, stroke;

  @override
  Widget build(BuildContext context) {
    final c = context.wj;
    return TweenAnimationBuilder<double>(
      tween: Tween(end: pct),
      duration: const Duration(seconds: 1),
      builder: (context, v, _) => CustomPaint(
        size: Size.square(size),
        painter: _RingPainter(v, stroke, c.tint2, c.primary),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.pct, this.stroke, this.track, this.color);
  final double pct, stroke;
  final Color track, color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect =
        Offset(stroke / 2, stroke / 2) &
        Size(size.width - stroke, size.height - stroke);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, math.pi * 2, false, p..color = track);
    if (pct > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        math.pi * 2 * pct,
        false,
        p..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.pct != pct || old.color != color || old.track != track;
}

const _presets = [
  (5, 'Quick reset', 'Breathe, sip, look away'),
  (10, 'Tea break', 'Stretch and refill'),
  (25, 'Pomodoro', 'Focus sprint'),
];

class _TimersTab extends StatefulWidget {
  const _TimersTab();

  @override
  State<_TimersTab> createState() => _TimersTabState();
}

class _TimersTabState extends State<_TimersTab> {
  int _pick = 25;
  int _custom = 15;

  Future<void> _start(AppController app, int min, String label) async {
    final t = app.models!.timers;
    for (final old in t.timers) {
      await t.deleteTimer(old.id);
    }
    final entry = await t.addTimer(label: label, durationSeconds: min * 60);
    await t.startTimer(entry.id);
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final c = context.wj;
    final vm = app.models!.timers;
    final current = vm.timers
        .where((t) => t.status != TimerStatus.idle)
        .firstOrNull;
    if (current != null) return _RunningTimer(timer: current);
    final preset = _presets.firstWhere((p) => p.$1 == _pick);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionLabel('Presets', top: 0),
        Row(
          children: [
            for (final p in _presets)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: WjChip(
                    label: '${p.$1}m${p.$1 == 25 ? ' · Pomo' : ''}',
                    selected: _pick == p.$1,
                    compact: true,
                    onTap: () => setState(() => _pick = p.$1),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Appear(
          key: ValueKey(_pick),
          pop: true,
          child: WjCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                SizedBox(
                  width: 96,
                  height: 96,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const Ring(pct: 1, size: 96, stroke: 8),
                      Text(
                        '${preset.$1}',
                        style: TextStyle(
                          fontFamily: WjFonts.display,
                          fontSize: 30,
                          color: c.ink,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        preset.$2,
                        style: WjText.subhead.copyWith(color: c.ink),
                      ),
                      Text(
                        preset.$3,
                        style: WjText.caption.copyWith(color: c.ink2),
                      ),
                      const SizedBox(height: 12),
                      WjButton(
                        label: 'Start',
                        icon: LucideIcons.play,
                        size: WjButtonSize.sm,
                        onPressed: () => _start(app, preset.$1, preset.$2),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SectionLabel('Custom timer'),
        WjCard(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: NumberStepper(
                  value: _custom,
                  unit: 'min',
                  min: 1,
                  max: 180,
                  inCard: true,
                  onChanged: (v) => setState(() => _custom = v),
                ),
              ),
              const SizedBox(width: 8),
              WjButton(
                label: 'Start',
                onPressed: () => _start(app, _custom, 'Custom timer'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: c.tint,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            children: [
              const Ojo(pose: OjoPose.curious, size: 56, shadow: false),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Stay locked in for a short sprint — OJO will cheer you on when the timer ends.',
                  style: WjText.caption.copyWith(color: c.ink2),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RunningTimer extends StatelessWidget {
  const _RunningTimer({required this.timer});
  final TimerEntry timer;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final c = context.wj;
    final vm = app.models!.timers;
    final remaining = vm.remainingSecondsFor(timer);
    final done = remaining <= 0 || timer.status == TimerStatus.completed;
    final running = timer.status == TimerStatus.running && !done;
    final mm = (remaining ~/ 60).toString().padLeft(2, '0');
    final ss = (remaining % 60).toString().padLeft(2, '0');
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        children: [
          SizedBox(
            width: 268,
            height: 268,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Ring(
                  pct: timer.durationSeconds == 0
                      ? 0
                      : remaining / timer.durationSeconds,
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      (done
                              ? 'Finished'
                              : running
                              ? timer.label
                              : 'Paused')
                          .toUpperCase(),
                      style: WjText.overline.copyWith(color: c.ink3),
                    ),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: mm),
                          TextSpan(
                            text: ':',
                            style: TextStyle(color: c.ink3),
                          ),
                          TextSpan(text: ss),
                        ],
                      ),
                      style: TextStyle(
                        fontFamily: WjFonts.display,
                        fontSize: 62,
                        height: 66 / 62,
                        color: c.ink,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    Text(
                      'of ${(timer.durationSeconds / 60).round()} min',
                      style: WjText.caption.copyWith(color: c.ink2),
                    ),
                  ],
                ),
                Positioned(
                  right: -28,
                  top: -24,
                  child: Transform.rotate(
                    angle: .244,
                    child: Ojo(
                      pose: done
                          ? OjoPose.wave
                          : running
                          ? OjoPose.curious
                          : OjoPose.sleep,
                      size: 104,
                      bounceKey: done ? 'd' : null,
                      float: running,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 280),
            child: Text(
              done
                  ? "Time's up! Nice focus. Stretch a little?"
                  : running
                  ? 'Head down, I will keep watch until the timer finishes.'
                  : 'Taking a breather. Resume when you are ready.',
              textAlign: TextAlign.center,
              style: WjText.body.copyWith(color: c.ink2),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              WjIconButton(
                icon: LucideIcons.rotateCcw,
                label: 'Reset',
                tone: WjIconTone.surface,
                onPressed: () => vm.deleteTimer(timer.id),
              ),
              const SizedBox(width: 16),
              if (done)
                WjButton(
                  label: 'Done',
                  icon: LucideIcons.check,
                  size: WjButtonSize.lg,
                  onPressed: () {
                    vm.deleteTimer(timer.id);
                    app.showToast('Great session!', OjoPose.wave);
                  },
                )
              else
                Semantics(
                  button: true,
                  label: running ? 'Pause' : 'Resume',
                  child: PressScale(
                    scale: .95,
                    onTap: () => running
                        ? vm.pauseTimer(timer.id)
                        : vm.startTimer(timer.id),
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: c.primary,
                        shape: BoxShape.circle,
                        boxShadow: c.lift,
                      ),
                      child: Icon(
                        running
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        size: 38,
                        color: c.onPrimary,
                      ),
                    ),
                  ),
                ),
              const SizedBox(width: 16),
              if (!done)
                Semantics(
                  button: true,
                  label: 'Add one minute',
                  child: PressScale(
                    onTap: () async {
                      await vm.editTimer(
                        timer.id,
                        durationSeconds: remaining + 60,
                      );
                      await vm.startTimer(timer.id);
                    },
                    child: Container(
                      height: 48,
                      constraints: const BoxConstraints(minWidth: 48),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: c.surface,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: c.soft,
                      ),
                      child: Text(
                        '+1m',
                        style: WjText.label.copyWith(color: c.primary),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AlarmsTab extends StatelessWidget {
  const _AlarmsTab();

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final c = context.wj;
    final alarms = app.models!.alarms.alarms;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 12),
          child: Text(
            "Alarms ring firmly at a set time. They are separate from OJO's soft nudges.",
            style: WjText.caption.copyWith(color: c.ink2),
          ),
        ),
        if (alarms.isEmpty)
          const EmptyState(title: 'No alarms', body: 'Sleep in? OJO approves.'),
        for (final a in alarms)
          Builder(
            builder: (context) {
              final d = EditDraft.fromReminder(a, app.prefs);
              final parts = fmtTime(d.time).split(' ');
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 200),
                  opacity: a.enabled ? 1 : .65,
                  child: WjCard(
                    onTap: () => showEditSheet(context, d),
                    padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: parts[0],
                                      style: TextStyle(
                                        fontFamily: WjFonts.display,
                                        fontSize: 40,
                                        height: 44 / 40,
                                        color: c.ink,
                                      ),
                                    ),
                                    TextSpan(
                                      text: ' ${parts[1]}',
                                      style: WjText.label.copyWith(
                                        color: c.ink2,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: a.title,
                                      style: WjText.label.copyWith(
                                        fontSize: 14.5,
                                        color: c.ink,
                                      ),
                                    ),
                                    TextSpan(
                                      text: '  · ${fmtDays(a.repeatDays)}',
                                      style: WjText.caption.copyWith(
                                        color: c.ink3,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 8),
                              DayDots(days: a.repeatDays),
                            ],
                          ),
                        ),
                        WjToggle(
                          on: a.enabled,
                          label: a.title.toLowerCase().contains('alarm')
                              ? a.title
                              : '${a.title} alarm',
                          onChanged: (v) =>
                              app.models!.alarms.toggleAlarm(a.id, v),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        WjButton(
          label: 'Add alarm',
          icon: LucideIcons.alarmClock,
          full: true,
          variant: WjButtonVariant.secondary,
          onPressed: () => Navigator.of(
            context,
          ).push(wjRoute(const AddReminderScreen(preset: WjType.alarm))),
        ),
      ],
    );
  }
}

/// New / edit note, with a colour picker.
class NoteEditorScreen extends StatefulWidget {
  const NoteEditorScreen({super.key, this.note});
  final Note? note;

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  late final _title = TextEditingController(text: widget.note?.title ?? '');
  late final _body = TextEditingController(text: widget.note?.content ?? '');
  late NoteTint _tint;
  bool _saved = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _tint = widget.note == null
        ? NoteTint.lav
        : AppScope.read(context).prefs.noteTint(widget.note!.id);
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saved) return;
    _saved = true;
    final app = AppScope.read(context);
    final vm = app.models!.notes;
    final title = _title.text.trim(), body = _body.text.trim();
    final n = widget.note;
    try {
      if (title.isEmpty && body.isEmpty) {
        if (n != null) await vm.deleteNote(n.id);
      } else if (n != null) {
        await vm.editNote(
          n.copyWith(
            title: title.isEmpty ? 'Untitled' : title,
            content: body,
            updatedAt: app.clock.now(),
          ),
        );
        app.prefs.setNoteTint(n.id, _tint);
      } else {
        final created = await vm.addNote(
          title: title.isEmpty ? 'Untitled' : title,
          content: body,
        );
        app.prefs.setNoteTint(created.id, _tint);
        app.showToast('Note saved. Safe with me.', OjoPose.wave);
      }
    } catch (_) {
      app.showToast('Could not save the note.', OjoPose.curious);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wj;
    final app = AppScope.read(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _save();
      },
      child: Scaffold(
        backgroundColor: c.bg,
        body: SafeArea(
          child: Column(
            children: [
              WjAppBar(
                title: widget.note == null ? 'New note' : 'Edit note',
                onBack: _save,
                actions: [
                  if (widget.note != null)
                    WjIconButton(
                      icon: LucideIcons.trash,
                      label: 'Delete note',
                      onPressed: () async {
                        _saved = true;
                        await app.models!.notes.deleteNote(widget.note!.id);
                        app.showToast('Note deleted.', OjoPose.neutral);
                        if (context.mounted) Navigator.pop(context);
                      },
                    ),
                ],
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      constraints: BoxConstraints(
                        minHeight: MediaQuery.sizeOf(context).height * .45,
                      ),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: noteColor(c, _tint),
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: c.soft,
                        border: Border.all(color: c.line),
                      ),
                      child: Column(
                        children: [
                          TextField(
                            controller: _title,
                            style: WjText.title.copyWith(
                              fontSize: 26,
                              color: c.ink,
                            ),
                            decoration: InputDecoration.collapsed(
                              hintText: 'Title',
                              hintStyle: WjText.title.copyWith(
                                fontSize: 26,
                                color: c.ink3,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _body,
                            minLines: 10,
                            maxLines: null,
                            style: WjText.body.copyWith(color: c.ink),
                            decoration: InputDecoration.collapsed(
                              hintText: 'Write something...',
                              hintStyle: WjText.body.copyWith(color: c.ink3),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const SizedBox(width: 4),
                        Text(
                          'Color',
                          style: WjText.caption.copyWith(
                            fontWeight: FontWeight.w600,
                            color: c.ink2,
                          ),
                        ),
                        for (final t in [
                          NoteTint.lav,
                          NoteTint.lilac,
                          NoteTint.cream,
                        ])
                          Semantics(
                            button: true,
                            selected: _tint == t,
                            label: t.name,
                            child: GestureDetector(
                              onTap: () => setState(() => _tint = t),
                              child: SizedBox(
                                width: 48,
                                height: 48,
                                child: Center(
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: noteColor(c, t),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: _tint == t ? c.primary : c.line,
                                        width: _tint == t ? 3 : 1,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: WjButton(
                  label: 'Save note',
                  icon: LucideIcons.check,
                  full: true,
                  size: WjButtonSize.lg,
                  onPressed: _save,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
