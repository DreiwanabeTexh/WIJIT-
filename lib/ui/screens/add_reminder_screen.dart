import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../app/app_controller.dart';
import '../app/format.dart';
import '../app/reminder_drafts.dart';
import '../app/reminder_types.dart';
import '../theme/wj_theme.dart';
import '../widgets/confetti.dart';
import '../widgets/ojo.dart';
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
      app.showToast('Give it a label first.', OjoPose.curious);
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
      warning ?? 'New reminder saved!',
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
      d != null && d.soft
          ? 'How often should I peek?'
          : 'When should I remind you?',
      "Pick OJO's line",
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
                      const SectionLabel('Wellness nudges · soft'),
                      _tiles(softTypes),
                      const SectionLabel('Schedule · firm'),
                      _tiles(hardTypes),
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
                                    : 'Label'),
                          controller: _label,
                          hint: d.type == WjType.meds
                              ? 'Iron supplement'
                              : (d.type == WjType.birthday
                                    ? "Dad's birthday"
                                    : 'What is it for?'),
                          onChanged: (v) => d.title = v,
                        ),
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
                    label: 'Next',
                    full: true,
                    size: WjButtonSize.lg,
                    onPressed: () => setState(() => _step = 2),
                  ),
          ),
      ],
    );
  }

  Widget _tiles(List<WjType> types) {
    final c = context.wj;
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.3,
      children: [
        for (final t in types)
          PressScale(
            onTap: () => _pick(t),
            semanticLabel: t.info.long,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(22),
                boxShadow: c.soft,
                border: Border.all(color: c.line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconBadge(icon: t.info.icon, size: 44),
                  const Spacer(),
                  Text(
                    t.info.long,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: WjText.label.copyWith(fontSize: 16, color: c.ink),
                  ),
                  Text(
                    t.info.blurb,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: WjText.caption.copyWith(color: c.ink2),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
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
                        Ojo(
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
                        ? 'Yay, all set!'
                        : 'Saved, with a heads-up',
                    style: WjText.display.copyWith(color: c.ink),
                  ),
                  const SizedBox(height: 8),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 300),
                    child: Text(
                      _syncWarning ??
                          (d.soft
                              ? 'I will peek in gently, only during your active hours.'
                              : d.type == WjType.alarm
                              ? 'Your alarm is set for ${fmtTime(d.time)} and will ring firmly.'
                              : 'I will remind you at ${fmtTime(d.time)}.'),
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
                              Text(
                                d.summary,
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
                    err ??
                        'OJO is peeking in. Switch to another app to see it.',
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
