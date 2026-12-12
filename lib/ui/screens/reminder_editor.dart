import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../app/app_controller.dart';
import '../app/format.dart';
import '../app/reminder_drafts.dart';
import '../app/reminder_types.dart';
import '../theme/wj_theme.dart';
import '../widgets/ojo.dart';
import '../widgets/speech_bubble.dart';
import '../widgets/wj_widgets.dart';

/// Timing fields shared by the edit sheet and the add flow (the design's `TimingFields`).
class TimingFields extends StatelessWidget {
  const TimingFields({super.key, required this.d, required this.onChanged});
  final EditDraft d;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.wj;
    if (d.usesInterval) {
      final (_, chips) = intervalOptions[d.type]!;
      // Remembered once picked, so stepping onto a preset value (60) keeps the stepper.
      final custom =
          d.customInterval ??
          !chips.map(chipMinutes).contains(d.intervalMinutes);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionLabel(
            d.type == WjType.screen ? 'After screen time' : 'Repeat every',
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final o in chips)
                WjChip(
                  label: o,
                  selected: !custom && chipMinutes(o) == d.intervalMinutes,
                  onTap: () {
                    d.intervalMinutes = chipMinutes(o);
                    d.customInterval = false;
                    onChanged();
                  },
                ),
              WjChip(
                label: 'Custom',
                selected: custom,
                onTap: () {
                  if (!custom) d.intervalMinutes = 90;
                  d.customInterval = true;
                  onChanged();
                },
              ),
            ],
          ),
          if (custom)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: NumberStepper(
                value: d.intervalMinutes,
                unit: 'min',
                min: 10,
                max: 240,
                step: 10,
                onChanged: (v) {
                  d.intervalMinutes = v;
                  onChanged();
                },
              ),
            ),
          const SectionLabel('Hours OJO can nudge you'),
          Row(
            children: [
              Expanded(
                child: TimeStepper(
                  label: 'From',
                  value: d.start,
                  step: 30,
                  onChanged: (v) {
                    d.start = v;
                    onChanged();
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TimeStepper(
                  label: 'Until',
                  value: d.end,
                  step: 30,
                  onChanged: (v) {
                    d.end = v;
                    onChanged();
                  },
                ),
              ),
            ],
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (d.type != WjType.birthday) ...[
          SectionLabel(d.type == WjType.bedtime ? 'Bedtime' : 'Time'),
          TimeStepper(
            label: switch (d.type) {
              WjType.bedtime => 'Wind down at',
              WjType.event => 'Starts at',
              _ => 'Remind me at',
            },
            value: d.time,
            step: 5,
            onChanged: (v) {
              d.time = v;
              onChanged();
            },
          ),
        ],
        if (d.type == WjType.event) ...[
          const SectionLabel('OJO gives a heads-up'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (label, minutes) in const [
                ('15 min before', 15),
                ('30 min before', 30),
                ('1 h before', 60),
                ('2 h before', 120),
                ('Off', 0),
              ])
                WjChip(
                  label: label,
                  selected: d.headsUpMinutes == minutes,
                  onTap: () {
                    d.headsUpMinutes = minutes;
                    onChanged();
                  },
                ),
            ],
          ),
        ],
        if (d.hasDays) ...[
          const SectionLabel('Days to repeat'),
          DayPicker(
            days: d.days,
            onChanged: (v) {
              d.days = v;
              onChanged();
            },
          ),
          if (d.days.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8, left: 4),
              child: Text(
                d.type == WjType.meds
                    ? 'No days picked. This reminder repeats daily.'
                    : 'No days picked. This alarm rings once.',
                style: WjText.caption.copyWith(color: c.ink3),
              ),
            ),
        ],
        if (d.hasDate) ...[
          SectionLabel(d.type == WjType.birthday ? 'Birthday' : 'Date'),
          PressScale(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: d.date,
                firstDate: DateTime(1900),
                lastDate: DateTime(2100),
              );
              if (picked != null) {
                d.date = picked;
                onChanged();
              }
            },
            child: Container(
              height: 56,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: c.surface2,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Icon(LucideIcons.calendarHeart, size: 20, color: c.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '${fmtDate(d.date)}${d.type == WjType.birthday ? '' : ', ${d.date.year}'}',
                      style: TextStyle(
                        fontFamily: WjFonts.display,
                        fontSize: 20,
                        color: c.ink,
                      ),
                    ),
                  ),
                  Text(
                    'Change',
                    style: WjText.label.copyWith(color: c.primary),
                  ),
                ],
              ),
            ),
          ),
          if (d.type == WjType.birthday)
            Padding(
              padding: const EdgeInsets.only(top: 8, left: 4),
              child: Text(
                'This birthday appears in Today every year.',
                style: WjText.caption.copyWith(color: c.ink3),
              ),
            ),
        ],
      ],
    );
  }
}

/// The dose for a medicine ("500 mg", "1 tablet"). Optional; OJO says it in
/// the heads-up before the dose.
class DosageField extends StatefulWidget {
  const DosageField({super.key, required this.d});
  final EditDraft d;

  @override
  State<DosageField> createState() => _DosageFieldState();
}

class _DosageFieldState extends State<DosageField> {
  late final _text = TextEditingController(text: widget.d.dosage);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: WjTextField(
      label: 'Dosage (optional)',
      controller: _text,
      hint: '500 mg, 1 tablet',
      onChanged: (v) => widget.d.dosage = v,
    ),
  );
}

/// What OJO says + OJO pose (the design's `MessageFields`).
class MessageFields extends StatelessWidget {
  const MessageFields({super.key, required this.d, required this.onChanged});
  final EditDraft d;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.wj;
    final presets = [...d.type.info.presets];
    if (!presets.contains(d.message) && d.message.trim().isNotEmpty) {
      presets.insert(0, d.message);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel('What OJO says'),
        for (final p in presets)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _SelectRow(
              selected: d.message == p,
              text: '“$p”',
              onTap: () {
                d.message = p;
                onChanged();
              },
            ),
          ),
        const SectionLabel('How OJO peeks in'),
        // Two rows of three so all six poses stay readable at 360 dp.
        for (final row in const [
          [OjoPose.curious, OjoPose.wave, OjoPose.talk],
          [OjoPose.neutral, OjoPose.shh, OjoPose.sleep],
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                for (final p in row)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Semantics(
                        selected: d.pose == p,
                        button: true,
                        label: '${p.label} pose',
                        child: PressScale(
                          onTap: () {
                            d.pose = p;
                            onChanged();
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: d.pose == p ? c.tint2 : c.surface,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: d.pose == p ? c.primary : c.line,
                                width: d.pose == p ? 2 : 1,
                              ),
                            ),
                            child: Column(
                              children: [
                                Ojo(pose: p, size: 48, shadow: false),
                                const SizedBox(height: 4),
                                Text(
                                  p.label,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: c.ink2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _SelectRow extends StatelessWidget {
  const _SelectRow({
    required this.selected,
    required this.text,
    required this.onTap,
  });
  final bool selected;
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.wj;
    return Semantics(
      selected: selected,
      button: true,
      child: PressScale(
        scale: .99,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: selected ? c.tint2 : c.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? c.primary : c.line,
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: selected ? c.primary : null,
                  shape: BoxShape.circle,
                  border: selected
                      ? null
                      : Border.all(
                          color: c.ink3.withValues(alpha: .5),
                          width: 2,
                        ),
                ),
                child: selected
                    ? Icon(LucideIcons.check, size: 14, color: c.onPrimary)
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(text, style: WjText.label.copyWith(color: c.ink)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The type badge row at the top of the editor.
class DraftHeader extends StatelessWidget {
  const DraftHeader({super.key, required this.d, this.trailing});
  final EditDraft d;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.wj;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: c.soft,
      ),
      child: Row(
        children: [
          IconBadge(icon: d.type.info.icon),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  (d.soft ? 'Wellness nudge' : 'Schedule').toUpperCase(),
                  style: WjText.overline.copyWith(color: c.ink3),
                ),
                Text(
                  d.type.info.long,
                  style: WjText.label.copyWith(fontSize: 16, color: c.ink),
                ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// A mini screen with OJO peeking and the bubble, for the add flow (the design's "Live preview").
class PeekPreview extends StatelessWidget {
  const PeekPreview({super.key, required this.d});
  final EditDraft d;

  @override
  Widget build(BuildContext context) {
    final info = d.type.info;
    return Container(
      height: 200,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, Color(0xFFF3EEFC), Color(0xFFD9C9F7)],
        ),
      ),
      child: Stack(
        children: [
          Opacity(
            opacity: .6,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _bar(112, 12),
                  const SizedBox(height: 8),
                  _bar(160, 12),
                  const SizedBox(height: 8),
                  Container(
                    width: 192,
                    height: 64,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .7),
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ],
              ),
            ),
          ),
          PeekingOjo(
            pose: d.pose,
            scale: .72,
            bounceKey: d.pose,
            prop: d.type.prop,
          ),
          Positioned(
            left: 58,
            bottom: 86,
            child: Transform.scale(
              scale: .86,
              alignment: Alignment.bottomLeft,
              child: Theme(
                data: buildWjTheme(WjColors.light),
                child: SpeechBubble(
                  text: d.message.isEmpty
                      ? info.lines[OjoTone.cheerful]!
                      : d.message,
                  actionLabel: info.pill,
                  prominent: info.prominent,
                  header: info.prominent
                      ? '${info.long} · ${fmtTime(d.time)}'
                      : null,
                  headerIcon: info.icon,
                  onAction: () {},
                ),
              ),
            ),
          ),
          Positioned(
            right: 12,
            top: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .7),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Live preview',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: WjColors.purpleDeep,
                ),
              ),
            ),
          ),
        ],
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

/// "Edit reminder" bottom sheet.
Future<void> showEditSheet(BuildContext context, EditDraft draft) {
  final app = AppScope.read(context);
  return showWjSheet(
    context,
    title: 'Edit reminder',
    builder: (ctx) => _EditBody(app: app, d: draft),
  );
}

class _EditBody extends StatefulWidget {
  const _EditBody({required this.app, required this.d});
  final AppController app;
  final EditDraft d;

  @override
  State<_EditBody> createState() => _EditBodyState();
}

class _EditBodyState extends State<_EditBody> {
  late final _label = TextEditingController(text: widget.d.title);

  @override
  void dispose() {
    _label.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.d;
    void changed() => setState(() {});
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DraftHeader(
          d: d,
          trailing: WjToggle(
            on: d.enabled,
            label: 'Enabled',
            onChanged: (v) => setState(() => d.enabled = v),
          ),
        ),
        if (!d.soft) ...[
          const SizedBox(height: 16),
          WjTextField(
            label: switch (d.type) {
              WjType.meds => 'Medicine name',
              WjType.birthday => 'Whose birthday?',
              _ => 'Reminder name',
            },
            controller: _label,
            hint: 'What is it for?',
            onChanged: (v) => d.title = v,
          ),
          if (d.type == WjType.meds) DosageField(d: d),
        ],
        TimingFields(d: d, onChanged: changed),
        if (d.hasMessage) MessageFields(d: d, onChanged: changed),
        const SizedBox(height: 24),
        WjButton(
          label: 'Save changes',
          full: true,
          size: WjButtonSize.lg,
          onPressed: () async {
            final err = await saveDraft(widget.app, d);
            if (!context.mounted) return;
            Navigator.pop(context);
            widget.app.showToast(
              err ?? 'Changes saved.',
              err == null ? OjoPose.wave : OjoPose.curious,
            );
          },
        ),
        const SizedBox(height: 4),
        WjButton(
          label: 'Remove reminder',
          full: true,
          variant: WjButtonVariant.ghost,
          onPressed: () async {
            await deleteDraft(widget.app, d);
            if (!context.mounted) return;
            Navigator.pop(context);
            widget.app.showToast('Removed. All tidy.', OjoPose.neutral);
          },
        ),
      ],
    );
  }
}
