import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../app/app_controller.dart';
import '../app/format.dart';
import '../app/reminder_drafts.dart';
import '../app/reminder_types.dart';
import '../theme/wj_theme.dart';
import '../widgets/confetti.dart';
import '../widgets/ojo.dart';
import '../widgets/ojo_puppet.dart';
import '../widgets/wj_widgets.dart';
import 'home_shell.dart';
import 'reminder_editor.dart';

/// "New reminder": pick a type, set the timing, pick OJO's line, then a happy confirmation.
class AddReminderScreen extends StatefulWidget {
  const AddReminderScreen({super.key, this.preset});

  /// Skips the type step (for example "Add alarm" from Notes & Timers).
  final WjType? preset;

  @override
  State<AddReminderScreen> createState() => _AddReminderScreenState();
}

class _AddReminderScreenState extends State<AddReminderScreen> {
  late int _step = widget.preset == null ? 0 : 1;
  late EditDraft? _d = widget.preset == null
      ? null
      : EditDraft.blank(widget.preset!);
  final _label = TextEditingController();
  bool _saving = false;
  String? _syncWarning;

  @override
  void dispose() {
    _label.dispose();
    super.dispose();
  }

  void _pick(WjType t) => setState(() {
    _d = EditDraft.blank(t);
    _label.text = _d!.title;
    _step = 1;
  });

  bool get _lastStep => _step == 2 || (_step == 1 && !(_d?.hasMessage ?? true));

  Future<void> _save() async {
    final app = AppScope.read(context);
    final d = _d!;
    if (!d.soft && d.title.trim().isEmpty) {
      app.showToast('Give your reminder a name.', OjoPose.curious);
      return;
    }
    setState(() => _saving = true);
    final err = await saveDraft(app, d);
    if (!mounted) return;
    setState(() => _saving = false);
    if (err != null) {
      app.showToast(err, OjoPose.curious);
      return;
    }
    final warning = switch (d.type) {
      WjType.alarm => app.models?.alarms.syncWarning,
      WjType.meds => app.models?.meds.syncWarning,
      _ => null,
    };
    setState(() {
      _syncWarning = warning;
      _step = 3;
    });
    app.showToast(
      warning ?? 'Reminder saved.',
      warning == null ? OjoPose.wave : OjoPose.curious,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wj;
    final d = _d;
    return Scaffold(
      backgroundColor: c.bg,
      body: Stack(
        children: [
          SafeArea(
            child: _step == 3 && d != null
                ? _done(context, d)
                : _flow(context, d),
          ),
          const ToastLayer(bottom: 100),
        ],
      ),
    );
  }

  Widget _flow(BuildContext context, EditDraft? d) {
    final c = context.wj;
    final titles = [
      'What should OJO remind you about?',
      switch (d?.type) {
        WjType.water || WjType.stretch => 'How often should I remind you?',
        WjType.screen => 'When should I suggest a screen break?',
        WjType.birthday => 'When is the birthday?',
        _ => 'When is the reminder due?',
      },
      'What should OJO say?',
    ];
    final total = d != null && !d.hasMessage ? 2 : 3;
    return Column(
      children: [
        SizedBox(
          height: 64,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                WjIconButton(
                  icon: _step == 0 || (widget.preset != null && _step == 1)
                      ? LucideIcons.x
                      : LucideIcons.arrowLeft,
                  label: _step == 0 ? 'Close' : 'Back',
                  onPressed: () =>
                      _step == 0 || (widget.preset != null && _step == 1)
                      ? Navigator.pop(context)
                      : setState(() => _step--),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'NEW REMINDER · STEP ${_step + 1} OF $total',
                        style: WjText.overline.copyWith(color: c.ink3),
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(end: (_step + 1) / total),
                          duration: const Duration(milliseconds: 500),
                          builder: (context, v, _) => LinearProgressIndicator(
                            value: v,
                            minHeight: 6,
                            backgroundColor: c.tint2,
                            color: c.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
              ],
            ),
          ),
        ),
        Expanded(
          child: ListView(
            key: ValueKey(_step),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              Appear(
                slide: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        titles[_step],
                        style: WjText.titleLg.copyWith(color: c.ink),
                      ),
                    ),
                    if (_step == 0) ...[
                      const SectionLabel('Soft nudges wait if you’re busy'),
                      _typeChoices(softTypes),
                      const SectionLabel(
                        'Firm reminders are tied to a schedule',
                      ),
                      _typeChoices(hardTypes),
                    ],
                    if (_step == 1 && d != null) ...[
                      const SizedBox(height: 16),
                      DraftHeader(d: d),
                      if (!d.soft) ...[
                        const SizedBox(height: 16),
                        WjTextField(
                          label: d.type == WjType.meds
                              ? 'Medicine name'
                              : (d.type == WjType.birthday
                                    ? 'Whose birthday?'
                                    : 'Reminder name'),
                          controller: _label,
                          hint: d.type == WjType.meds
                              ? 'Iron supplement'
                              : (d.type == WjType.birthday
                                    ? "Dad's birthday"
                                    : 'What is it for?'),
                          onChanged: (v) => d.title = v,
                        ),
                        if (d.type == WjType.meds) DosageField(d: d),
                      ],
                      TimingFields(d: d, onChanged: () => setState(() {})),
                      if (!d.hasMessage) ...[
                        const SizedBox(height: 20),
                        PeekPreview(d: d),
                      ],
                    ],
                    if (_step == 2 && d != null) ...[
                      const SizedBox(height: 16),
                      PeekPreview(d: d),
                      MessageFields(d: d, onChanged: () => setState(() {})),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        if (_step > 0 && d != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: _lastStep
                ? WjButton(
                    label: _saving ? 'Saving...' : 'Save reminder',
                    icon: LucideIcons.sparkles,
                    full: true,
                    size: WjButtonSize.lg,
                    onPressed: _saving ? null : _save,
                  )
                : WjButton(
                    label: 'Next: choose a message',
                    full: true,
                    size: WjButtonSize.lg,
                    onPressed: () => setState(() => _step = 2),
                  ),
          ),
      ],
    );
  }

  Widget _typeChoices(List<WjType> types) {
    final c = context.wj;
    return Column(
      children: [
        for (final t in types)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: PressScale(
              onTap: () => _pick(t),
              semanticLabel: t.info.long,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: c.soft,
                  border: Border.all(color: c.line),
                ),
                child: Row(
                  children: [
                    IconBadge(icon: t.info.icon, size: 44),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t.info.long,
                            style: WjText.label.copyWith(
                              fontSize: 16,
                              color: c.ink,
                            ),
                          ),
                          Text(switch (t) {
                            WjType.meds => 'A reminder for your dose',
                            WjType.birthday => 'A yearly birthday reminder',
                            _ => t.info.blurb,
                          }, style: WjText.caption.copyWith(color: c.ink2)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  String _confirmation(EditDraft d) {
    final time = fmtTime(d.time);
    final hours = 'between ${fmtTime(d.start)} and ${fmtTime(d.end)}';
    final date = '${fmtDate(d.date)}, ${d.date.year}';
    return switch (d.type) {
      WjType.water || WjType.stretch =>
        'I’ll peek in every ${d.intervalMinutes} min $hours if you’re free.',
      WjType.screen =>
        'I’ll suggest a break after ${d.intervalMinutes} min of screen time '
            '$hours if you’re free.',
      WjType.bedtime => 'I’ll peek in at $time each night if you’re free.',
      WjType.alarm =>
        d.days.isEmpty
            ? 'Your alarm will ring once at $time.'
            : 'Your alarm will ring at $time (${fmtDays(d.days)}).',
      WjType.meds =>
        d.days.isEmpty
            ? 'Your medication reminder will ring at $time every day.'
            : 'Your medication reminder will ring at $time (${fmtDays(d.days)}).',
      WjType.event => 'Your event will show in Today on $date at $time.',
      WjType.birthday =>
        'Your birthday reminder will show in Today every year '
            'on ${fmtDate(d.date)}.',
    };
  }

  Widget _done(BuildContext context, EditDraft d) {
    final c = context.wj;
    final app = AppScope.read(context);
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
            child: Appear(
              child: Column(
                children: [
                  SizedBox(
                    width: 250,
                    height: 250,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned.fill(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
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
                        if (_syncWarning == null) const Confetti(),
                        OjoPuppet(
                          pose: _syncWarning == null
                              ? OjoPose.wave
                              : OjoPose.curious,
                          size: 200,
                          bounceKey: 'ok',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    _syncWarning == null
                        ? 'Reminder saved'
                        : 'Saved, with a heads-up',
                    style: WjText.display.copyWith(color: c.ink),
                  ),
                  const SizedBox(height: 8),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 300),
                    child: Text(
                      _syncWarning ?? _confirmation(d),
                      textAlign: TextAlign.center,
                      style: WjText.body.copyWith(color: c.ink2),
                    ),
                  ),
                  const SizedBox(height: 24),
                  WjCard(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        IconBadge(icon: d.type.info.icon),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                d.title.trim().isEmpty
                                    ? d.type.info.long
                                    : d.title,
                                style: WjText.label.copyWith(
                                  fontSize: 16,
                                  color: c.ink,
                                ),
                              ),
                              if (_syncWarning != null)
                                Text(
                                  d.type == WjType.meds && d.days.isEmpty
                                      ? '${fmtTime(d.time)} · Every day'
                                      : d.summary,
                                  style: WjText.caption.copyWith(color: c.ink2),
                                ),
                            ],
                          ),
                        ),
                        Icon(LucideIcons.check, size: 22, color: c.primary),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          child: Column(
            children: [
              WjButton(
                label: 'Preview the peek',
                icon: LucideIcons.eye,
                full: true,
                size: WjButtonSize.lg,
                variant: WjButtonVariant.secondary,
                onPressed: () async {
                  final err = await app.testPeek(
                    d.type,
                    line: d.hasMessage ? d.message : null,
                    pose: d.pose,
                  );
                  app.showToast(
                    err ?? 'OJO is peeking in now.',
                    err == null ? OjoPose.wave : OjoPose.curious,
                  );
                },
              ),
              const SizedBox(height: 8),
              WjButton(
                label: 'Back to reminders',
                full: true,
                size: WjButtonSize.lg,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
