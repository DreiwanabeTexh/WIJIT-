import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../app/format.dart';
import '../theme/wj_theme.dart';
import 'ojo.dart';
import 'ojo_puppet.dart';

// The design's component kit (`components/ui.tsx`, `brand.tsx`, `phone.tsx`).

enum WjButtonVariant { primary, secondary, tonal, ghost, white }

enum WjButtonSize { lg, md, sm }

/// Pill button with a press-scale, in the design's five variants.
class WjButton extends StatelessWidget {
  const WjButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = WjButtonVariant.primary,
    this.size = WjButtonSize.md,
    this.icon,
    this.trailing,
    this.full = false,
    this.radius,
    this.foreground,
  });

  final String label;
  final VoidCallback? onPressed;
  final WjButtonVariant variant;
  final WjButtonSize size;
  final IconData? icon, trailing;
  final bool full;
  final double? radius;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final c = context.wj;
    final (
      Color bg,
      Color fg,
      List<BoxShadow> shadow,
      Border? border,
    ) = switch (variant) {
      WjButtonVariant.primary => (c.primary, c.onPrimary, c.primaryGlow, null),
      WjButtonVariant.secondary => (
        c.surface,
        c.primary,
        const <BoxShadow>[],
        Border.all(color: c.primary.withValues(alpha: .25)),
      ),
      WjButtonVariant.tonal => (c.tint2, c.onTint, const <BoxShadow>[], null),
      WjButtonVariant.ghost => (
        Colors.transparent,
        c.primary,
        const <BoxShadow>[],
        null,
      ),
      WjButtonVariant.white => (
        Colors.white,
        WjColors.purple,
        [
          BoxShadow(
            color: Colors.black.withValues(alpha: .35),
            blurRadius: 20,
            spreadRadius: -8,
            offset: const Offset(0, 8),
          ),
        ],
        null,
      ),
    };
    final (
      double h,
      double px,
      double fs,
      double iconSize,
      double gap,
    ) = switch (size) {
      WjButtonSize.lg => (56.0, 28.0, 17.0, 20.0, 10.0),
      WjButtonSize.md => (48.0, 20.0, 15.5, 20.0, 8.0),
      WjButtonSize.sm => (40.0, 16.0, 14.5, 17.0, 6.0),
    };
    final enabled = onPressed != null;
    final color = foreground ?? fg;
    final r = BorderRadius.circular(radius ?? h / 2);
    return Opacity(
      opacity: enabled ? 1 : .45,
      child: PressScale(
        onTap: onPressed,
        child: Container(
          height: h,
          width: full ? double.infinity : null,
          padding: EdgeInsets.symmetric(horizontal: px),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: r,
            boxShadow: enabled ? shadow : null,
            border: border,
          ),
          child: Row(
            mainAxisSize: full ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: iconSize, color: color),
                SizedBox(width: gap),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: WjText.label.copyWith(fontSize: fs, color: color),
                ),
              ),
              if (trailing != null) ...[
                SizedBox(width: gap),
                Icon(trailing, size: iconSize, color: color),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Scales its child to 0.97 while pressed (`active:scale-[0.97]`).
class PressScale extends StatefulWidget {
  const PressScale({
    super.key,
    required this.child,
    this.onTap,
    this.scale = .97,
    this.semanticLabel,
  });
  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  final String? semanticLabel;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _down = false;

  void _set(bool v) {
    if (widget.onTap != null && v != _down) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: widget.onTap != null,
      label: widget.semanticLabel,
      // The label already names the button; don't read the inner text twice.
      excludeSemantics: widget.semanticLabel != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _set(true),
        onTapUp: (_) => _set(false),
        onTapCancel: () => _set(false),
        onTap: widget.onTap == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                widget.onTap!();
              },
        child: AnimatedScale(
          scale: _down ? widget.scale : 1,
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
          child: widget.child,
        ),
      ),
    );
  }
}

enum WjIconTone { plain, tint, surface }

/// 48 dp round icon button with an optional count badge.
class WjIconButton extends StatelessWidget {
  const WjIconButton({
    super.key,
    required this.icon,
    required this.label,
    this.onPressed,
    this.tone = WjIconTone.plain,
    this.badge = 0,
    this.color,
  });
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final WjIconTone tone;
  final int badge;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.wj;
    final (Color bg, Color fg, List<BoxShadow>? sh) = switch (tone) {
      WjIconTone.tint => (c.tint, c.primary, null),
      WjIconTone.surface => (c.surface, c.ink, c.soft),
      WjIconTone.plain => (Colors.transparent, c.ink, null),
    };
    return Tooltip(
      message: label,
      child: PressScale(
        scale: .95,
        onTap: onPressed,
        semanticLabel: label,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: bg,
                  shape: BoxShape.circle,
                  boxShadow: sh,
                ),
                child: Icon(icon, size: 22, color: color ?? fg),
              ),
              if (badge > 0)
                Positioned(right: 6, top: 6, child: CountBadge(count: badge)),
            ],
          ),
        ),
      ),
    );
  }
}

class CountBadge extends StatelessWidget {
  const CountBadge({super.key, required this.count, this.ring});
  final int count;
  final Color? ring;

  @override
  Widget build(BuildContext context) {
    final c = context.wj;
    return Container(
      constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: c.primary,
        borderRadius: BorderRadius.circular(9),
        border: ring == null ? null : Border.all(color: ring!, width: 2),
      ),
      alignment: Alignment.center,
      child: Text(
        '$count',
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          color: c.onPrimary,
          height: 1.2,
        ),
      ),
    );
  }
}

/// The design's switch: a check in the thumb when on, springy slide.
class WjToggle extends StatelessWidget {
  const WjToggle({
    super.key,
    required this.on,
    required this.onChanged,
    required this.label,
    this.small = false,
  });
  final bool on;
  final ValueChanged<bool>? onChanged;
  final String label;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final c = context.wj;
    final w = small ? 46.0 : 52.0;
    final h = small ? 28.0 : 32.0;
    final thumb = on ? h - 8 : h - 14;
    return Semantics(
      toggled: on,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onChanged == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                onChanged!(!on);
              },
        child: SizedBox(
          height: 48,
          width: w + 4,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: w,
              height: h,
              decoration: BoxDecoration(
                color: on ? c.primary : c.surface2,
                borderRadius: BorderRadius.circular(h / 2),
                border: on
                    ? null
                    : Border.all(color: c.ink3.withValues(alpha: .5), width: 2),
              ),
              child: Stack(
                children: [
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 300),
                    curve: WjCurves.springy,
                    left: on ? w - thumb - 4 : 5,
                    top: (h - thumb) / 2 - (on ? 0 : 2),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      curve: WjCurves.springy,
                      width: thumb,
                      height: thumb,
                      decoration: BoxDecoration(
                        color: on ? c.onPrimary : c.ink3,
                        shape: BoxShape.circle,
                      ),
                      child: on
                          ? Icon(
                              LucideIcons.check,
                              size: thumb * .6,
                              color: c.primary,
                            )
                          : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Filter chip: filled primary with a check when selected.
class WjChip extends StatelessWidget {
  const WjChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.icon,
    this.quiet = false,
    this.compact = false,
  });
  final String label;

  /// [compact] is for chips that share a row three ways on a 360 dp phone:
  /// tighter padding, and the label scales down instead of overflowing.
  final bool selected, quiet, compact;
  final VoidCallback? onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.wj;
    final fg = selected ? c.onPrimary : c.ink2;
    final iconSize = compact ? 14.0 : 16.0;
    final gap = SizedBox(width: compact ? 4 : 6);
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (selected && icon == null) ...[
          Icon(LucideIcons.check, size: iconSize, color: fg),
          gap,
        ],
        if (icon != null) ...[Icon(icon, size: iconSize, color: fg), gap],
        Text(label, style: WjText.label.copyWith(fontSize: 14.5, color: fg)),
      ],
    );
    return PressScale(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 40,
        padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 16),
        decoration: BoxDecoration(
          color: selected ? c.primary : (quiet ? c.surface2 : c.surface),
          borderRadius: BorderRadius.circular(20),
          border: selected || quiet ? null : Border.all(color: c.line),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: const Color(0xFF655497).withValues(alpha: .8),
                    blurRadius: 14,
                    spreadRadius: -8,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: compact
            ? FittedBox(fit: BoxFit.scaleDown, child: content)
            : content,
      ),
    );
  }
}

enum PillTone { tint, primary, cream, glass }

class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    this.icon,
    this.tone = PillTone.tint,
    this.onTap,
  });
  final String label;
  final IconData? icon;
  final PillTone tone;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.wj;
    final (Color bg, Color fg) = switch (tone) {
      PillTone.tint => (c.tint, c.isDark ? c.primary : c.primaryStrong),
      PillTone.primary => (c.primary, c.onPrimary),
      PillTone.cream => (c.surface2, c.ink2),
      PillTone.glass => (
        c.isDark
            ? Colors.black.withValues(alpha: .3)
            : Colors.white.withValues(alpha: .7),
        c.isDark ? WjColors.lilac : WjColors.purpleDeep,
      ),
    };
    final pill = Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: WjText.caption.copyWith(
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
    return onTap == null ? pill : PressScale(onTap: onTap, child: pill);
  }
}

/// Segmented tabs with a sliding white thumb.
class WjSegmented<T> extends StatelessWidget {
  const WjSegmented({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
  });
  final T value;
  final List<(T, String)> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.wj;
    final idx = options
        .indexWhere((o) => o.$1 == value)
        .clamp(0, options.length - 1);
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.tint,
        borderRadius: BorderRadius.circular(999),
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth / options.length;
          return SizedBox(
            height: 44,
            child: Stack(
              children: [
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 300),
                  curve: const Cubic(.3, .9, .3, 1),
                  left: idx * w,
                  width: w,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(999),
                      boxShadow: c.soft,
                    ),
                  ),
                ),
                Row(
                  children: [
                    for (final o in options)
                      Expanded(
                        child: Semantics(
                          selected: o.$1 == value,
                          button: true,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => onChanged(o.$1),
                            child: Center(
                              child: AnimatedDefaultTextStyle(
                                duration: const Duration(milliseconds: 200),
                                style: WjText.label.copyWith(
                                  color: o.$1 == value ? c.onTint : c.ink2,
                                ),
                                child: Text(
                                  o.$2,
                                  maxLines: 1,
                                  overflow: TextOverflow.fade,
                                  softWrap: false,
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
          );
        },
      ),
    );
  }
}

/// Rounded white card with the soft shadow.
class WjCard extends StatelessWidget {
  const WjCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.color,
    this.radius = 24,
    this.margin,
    this.gradient,
    this.border,
  });
  final Widget child;
  final EdgeInsetsGeometry? padding, margin;
  final VoidCallback? onTap;
  final Color? color;
  final double radius;
  final Gradient? gradient;
  final BoxBorder? border;

  @override
  Widget build(BuildContext context) {
    final c = context.wj;
    final card = Container(
      margin: margin,
      padding: padding,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: gradient == null ? (color ?? c.surface) : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: c.soft,
        border: border,
      ),
      child: child,
    );
    return onTap == null
        ? card
        : PressScale(scale: .99, onTap: onTap, child: card);
  }
}

/// Divider between rows inside a card.
class CardRows extends StatelessWidget {
  const CardRows({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final line = context.wj.line;
    return Column(
      children: [
        for (var i = 0; i < children.length; i++)
          DecoratedBox(
            decoration: BoxDecoration(
              border: i == 0 ? null : Border(top: BorderSide(color: line)),
            ),
            child: children[i],
          ),
      ],
    );
  }
}

enum BadgeTone { tint, primary, cream, lilac }

class IconBadge extends StatelessWidget {
  const IconBadge({
    super.key,
    required this.icon,
    this.size = 48,
    this.tone = BadgeTone.tint,
  });
  final IconData icon;
  final double size;
  final BadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final c = context.wj;
    final (Color bg, Color fg) = switch (tone) {
      BadgeTone.tint => (c.tint, c.primary),
      BadgeTone.primary => (c.primary, c.onPrimary),
      BadgeTone.cream => (c.surface2, c.ink2),
      BadgeTone.lilac => (c.tint2, c.onTint),
    };
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(size * .36),
      ),
      child: Icon(icon, size: size * .46, color: fg),
    );
  }
}

class WjListTile extends StatelessWidget {
  const WjListTile({
    super.key,
    this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });
  final Widget? leading, trailing;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.wj;
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 64),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 14)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: WjText.label.copyWith(fontSize: 16, color: c.ink),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: WjText.caption.copyWith(color: c.ink2),
                    ),
                  ],
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
    return onTap == null ? row : InkWell(onTap: onTap, child: row);
  }
}

/// Thick track slider with a ring thumb (`wj-range`).
class WjSlider extends StatelessWidget {
  const WjSlider({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    required this.label,
    this.divisions,
  });
  final double value, min, max;
  final ValueChanged<double> onChanged;
  final String label;
  final int? divisions;

  @override
  Widget build(BuildContext context) {
    final c = context.wj;
    return SliderTheme(
      data: SliderThemeData(
        trackHeight: 10,
        activeTrackColor: c.primary,
        inactiveTrackColor: c.tint2,
        thumbColor: c.surface,
        overlayColor: c.primary.withValues(alpha: .12),
        thumbShape: _RingThumb(c.primary, c.surface),
        tickMarkShape: SliderTickMarkShape.noTickMark,
        trackShape: const RoundedRectSliderTrackShape(),
        showValueIndicator: ShowValueIndicator.never,
      ),
      child: Semantics(
        label: label,
        child: Slider(
          value: value,
          min: min,
          max: max,
          divisions: divisions,
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _RingThumb extends SliderComponentShape {
  const _RingThumb(this.ring, this.fill);
  final Color ring, fill;

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) => const Size(28, 28);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final canvas = context.canvas;
    canvas.drawCircle(
      center + const Offset(0, 3),
      13,
      Paint()
        ..color = const Color(0x553C286E)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.drawCircle(center, 14, Paint()..color = ring);
    canvas.drawCircle(center, 10, Paint()..color = fill);
  }
}

/// Filled text field with a label above.
class WjTextField extends StatelessWidget {
  const WjTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.multiline = false,
    this.onChanged,
  });
  final String label;
  final String? hint;
  final TextEditingController controller;
  final bool multiline;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.wj;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 6),
          child: Text(
            label,
            style: WjText.caption.copyWith(
              fontWeight: FontWeight.w600,
              color: c.ink2,
            ),
          ),
        ),
        TextField(
          controller: controller,
          onChanged: onChanged,
          minLines: multiline ? 3 : 1,
          maxLines: multiline ? 3 : 1,
          style: WjText.body.copyWith(color: c.ink),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: WjText.body.copyWith(color: c.ink3),
            filled: true,
            fillColor: c.surface2,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 17,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(
                color: c.primary.withValues(alpha: .4),
                width: 2,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// −/+ stepper around a big time (minutes of day). Tap the time to pick it
/// on a clock; hold −/+ to keep stepping.
class TimeStepper extends StatelessWidget {
  const TimeStepper({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.step = 15,
  });
  final String label;
  final int value, step;
  final ValueChanged<int> onChanged;

  Future<void> _pick(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: value ~/ 60, minute: value % 60),
      helpText: label.toUpperCase(),
    );
    if (picked != null) onChanged(picked.hour * 60 + picked.minute);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wj;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.surface2,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          _StepBtn(
            icon: LucideIcons.minus,
            label: '$label earlier',
            onTap: () => onChanged((value - step + 1440) % 1440),
          ),
          Expanded(
            child: Semantics(
              button: true,
              excludeSemantics: true,
              label: '$label ${fmtTime(value)}. Change',
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => _pick(context),
                child: Column(
                  children: [
                    Text(
                      label.toUpperCase(),
                      style: WjText.overline.copyWith(color: c.ink3),
                    ),
                    FittedBox(
                      child: Text(
                        fmtTime(value),
                        style: TextStyle(
                          fontFamily: WjFonts.display,
                          fontSize: 22,
                          height: 28 / 22,
                          color: c.ink,
                          decoration: TextDecoration.underline,
                          decorationColor: c.primary.withValues(alpha: .35),
                          decorationStyle: TextDecorationStyle.dotted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          _StepBtn(
            icon: LucideIcons.plus,
            label: '$label later',
            onTap: () => onChanged((value + step) % 1440),
          ),
        ],
      ),
    );
  }
}

/// −/+ stepper around a number with a unit ("90 min"). Tap the number to
/// type it; hold −/+ to keep counting.
class NumberStepper extends StatelessWidget {
  const NumberStepper({
    super.key,
    required this.value,
    required this.unit,
    required this.onChanged,
    this.min = 1,
    this.max = 999,
    this.step = 1,
    this.inCard = false,
  });
  final int value, min, max, step;
  final String unit;
  final ValueChanged<int> onChanged;
  final bool inCard;

  Future<void> _type(BuildContext context) async {
    final typed = await showDialog<int>(
      context: context,
      builder: (_) =>
          _NumberDialog(value: value, unit: unit, min: min, max: max),
    );
    if (typed != null) onChanged(typed);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wj;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: inCard ? null : c.surface2,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          _StepBtn(
            icon: LucideIcons.minus,
            label: 'Less',
            filled: inCard,
            onTap: () => onChanged((value - step).clamp(min, max)),
          ),
          Expanded(
            child: Semantics(
              button: true,
              excludeSemantics: true,
              label: '$value $unit. Change',
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => _type(context),
                child: _number(c),
              ),
            ),
          ),
          _StepBtn(
            icon: LucideIcons.plus,
            label: 'More',
            filled: inCard,
            onTap: () => onChanged((value + step).clamp(min, max)),
          ),
        ],
      ),
    );
  }

  Widget _number(WjColors c) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$value',
            style: TextStyle(
              fontFamily: WjFonts.display,
              fontSize: inCard ? 30 : 22,
              color: c.ink,
              decoration: TextDecoration.underline,
              decorationColor: c.primary.withValues(alpha: .35),
              decorationStyle: TextDecorationStyle.dotted,
            ),
          ),
          TextSpan(
            text: ' $unit',
            style: inCard
                ? WjText.label.copyWith(color: c.ink2)
                : TextStyle(
                    fontFamily: WjFonts.display,
                    fontSize: 22,
                    color: c.ink,
                  ),
          ),
        ],
      ),
      textAlign: TextAlign.center,
    ),
  );
}

/// Type a number for [NumberStepper]; returns it kept inside [min]..[max].
class _NumberDialog extends StatefulWidget {
  const _NumberDialog({
    required this.value,
    required this.unit,
    required this.min,
    required this.max,
  });
  final int value, min, max;
  final String unit;

  @override
  State<_NumberDialog> createState() => _NumberDialogState();
}

class _NumberDialogState extends State<_NumberDialog> {
  late final _text = TextEditingController(text: '${widget.value}')
    ..selection = TextSelection(
      baseOffset: 0,
      extentOffset: '${widget.value}'.length,
    );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _done() {
    final typed = int.tryParse(_text.text.trim());
    Navigator.pop(context, typed?.clamp(widget.min, widget.max));
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('How many ${widget.unit == 'min' ? 'minutes' : widget.unit}?'),
    content: TextField(
      controller: _text,
      autofocus: true,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.done,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: InputDecoration(
        suffixText: widget.unit,
        helperText: 'From ${widget.min} to ${widget.max}',
      ),
      onSubmitted: (_) => _done(),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      TextButton(onPressed: _done, child: const Text('Set')),
    ],
  );
}

/// −/+ button: a tap moves one step, holding keeps stepping until let go.
class _StepBtn extends StatefulWidget {
  const _StepBtn({
    required this.icon,
    required this.label,
    required this.onTap,
    this.filled = false,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool filled;

  @override
  State<_StepBtn> createState() => _StepBtnState();
}

class _StepBtnState extends State<_StepBtn> {
  Timer? _repeat;

  void _start() {
    widget.onTap();
    // widget.onTap, not a captured copy: each step rebuilds with the new value.
    _repeat = Timer.periodic(
      const Duration(milliseconds: 90),
      (_) => widget.onTap(),
    );
  }

  void _stop() {
    _repeat?.cancel();
    _repeat = null;
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wj;
    return Semantics(
      button: true,
      label: widget.label,
      child: GestureDetector(
        onLongPressStart: (_) => _start(),
        onLongPressEnd: (_) => _stop(),
        onLongPressCancel: _stop,
        child: Material(
          color: widget.filled ? c.surface2 : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: widget.onTap,
            child: SizedBox(
              width: 48,
              height: 48,
              child: Icon(widget.icon, size: 20, color: c.primary),
            ),
          ),
        ),
      ),
    );
  }
}

/// Seven round day toggles, Sunday first. [days] holds ISO weekdays.
class DayPicker extends StatelessWidget {
  const DayPicker({super.key, required this.days, required this.onChanged});
  final Set<int> days;
  final ValueChanged<Set<int>> onChanged;

  static const _names = {
    7: 'Sunday',
    1: 'Monday',
    2: 'Tuesday',
    3: 'Wednesday',
    4: 'Thursday',
    5: 'Friday',
    6: 'Saturday',
  };

  @override
  Widget build(BuildContext context) {
    final c = context.wj;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (var i = 0; i < 7; i++)
          Semantics(
            label: _names[daysSunFirst[i]],
            selected: days.contains(daysSunFirst[i]),
            button: true,
            child: PressScale(
              onTap: () {
                final d = daysSunFirst[i];
                onChanged(
                  days.contains(d)
                      ? (Set.of(days)..remove(d))
                      : (Set.of(days)..add(d)),
                );
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: days.contains(daysSunFirst[i])
                      ? c.primary
                      : c.surface2,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  dayLetters[i],
                  style: WjText.label.copyWith(
                    color: days.contains(daysSunFirst[i])
                        ? c.onPrimary
                        : c.ink2,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class DayDots extends StatelessWidget {
  const DayDots({super.key, required this.days});
  final Set<int> days;

  @override
  Widget build(BuildContext context) {
    final c = context.wj;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 7; i++)
          Container(
            width: 20,
            height: 20,
            margin: const EdgeInsets.only(right: 4),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: days.contains(daysSunFirst[i]) ? c.tint2 : null,
              shape: BoxShape.circle,
            ),
            child: Text(
              dayLetters[i],
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: days.contains(daysSunFirst[i]) ? c.onTint : c.ink3,
              ),
            ),
          ),
      ],
    );
  }
}

/// The design's bottom sheet: grab handle, title, round close button.
Future<T?> showWjSheet<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.wj.bg,
    barrierColor: WjColors.night.withValues(alpha: .35),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * .86,
    ),
    builder: (ctx) {
      final c = ctx.wj;
      return Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
              child: Column(
                children: [
                  Container(
                    width: 40,
                    height: 6,
                    decoration: BoxDecoration(
                      color: c.ink3.withValues(alpha: .4),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: WjText.title.copyWith(color: c.ink),
                        ),
                      ),
                      WjIconButton(
                        icon: LucideIcons.x,
                        label: 'Close',
                        tone: WjIconTone.tint,
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                child: builder(ctx),
              ),
            ),
          ],
        ),
      );
    },
  );
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    this.body,
    this.pose = OjoPose.sleep,
    this.action,
  });
  final String title;
  final String? body;
  final OjoPose pose;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = context.wj;
    return Appear(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
        child: Column(
          children: [
            Container(
              width: 176,
              height: 176,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: c.tint, shape: BoxShape.circle),
              child: OjoPuppet(
                pose: pose,
                size: 140,
                zzz: pose == OjoPose.sleep,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: WjText.title.copyWith(color: c.ink),
            ),
            if (body != null) ...[
              const SizedBox(height: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 260),
                child: Text(
                  body!,
                  textAlign: TextAlign.center,
                  style: WjText.body.copyWith(color: c.ink2),
                ),
              ),
            ],
            if (action != null) ...[const SizedBox(height: 24), action!],
          ],
        ),
      ),
    );
  }
}

/// Overline section label ("PRESETS").
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.top = 20});
  final String text;
  final double top;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(left: 4, top: top, bottom: 8),
    child: Text(
      text.toUpperCase(),
      style: WjText.overline.copyWith(color: context.wj.ink3),
    ),
  );
}

/// Fade + rise on first build (`anim-screen-in`), or slide from the right (`anim-slide-in`).
class Appear extends StatefulWidget {
  const Appear({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.slide = false,
    this.pop = false,
  });
  final Widget child;
  final Duration delay;
  final bool slide, pop;

  @override
  State<Appear> createState() => _AppearState();
}

class _AppearState extends State<Appear> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: widget.pop ? 420 : 380),
  );

  @override
  void initState() {
    super.initState();
    if (widget.delay == Duration.zero) {
      _c.forward();
    } else {
      Future.delayed(widget.delay, () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curve = CurvedAnimation(
      parent: _c,
      curve: widget.pop ? WjCurves.pop : WjCurves.screenIn,
    );
    return AnimatedBuilder(
      animation: curve,
      builder: (context, child) {
        final t = curve.value;
        final Widget moved = widget.pop
            ? Transform.scale(scale: .86 + .14 * t, child: child)
            : Transform.translate(
                offset: widget.slide
                    ? Offset(28 * (1 - t), 0)
                    : Offset(0, 10 * (1 - t)),
                child: child,
              );
        return Opacity(opacity: _c.value.clamp(0.0, 1.0), child: moved);
      },
      child: widget.child,
    );
  }
}

/// The wordmark picture. [white] for purple backgrounds; otherwise follows the theme.
class Wordmark extends StatelessWidget {
  const Wordmark({super.key, this.height = 28, this.white});
  final double height;
  final bool? white;

  @override
  Widget build(BuildContext context) {
    final w = white ?? context.wj.isDark;
    return Semantics(
      label: 'wijit',
      image: true,
      child: Image.asset(
        w
            ? 'assets/brand/wordmark-white.png'
            : 'assets/brand/wordmark-purple.png',
        height: height,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => SizedBox(height: height),
      ),
    );
  }
}

class AppIconImage extends StatelessWidget {
  const AppIconImage({super.key, this.size = 56});
  final double size;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(size * .3),
    child: Image.asset(
      'assets/brand/app-icon.png',
      width: size,
      height: size,
      errorBuilder: (_, _, _) => SizedBox(width: size, height: size),
    ),
  );
}

/// Title bar: optional back button, title + subtitle or the wordmark, actions.
class WjAppBar extends StatelessWidget {
  const WjAppBar({
    super.key,
    this.title,
    this.subtitle,
    this.onBack,
    this.actions = const [],
    this.logo = false,
  });
  final String? title, subtitle;
  final VoidCallback? onBack;
  final List<Widget> actions;
  final bool logo;

  @override
  Widget build(BuildContext context) {
    final c = context.wj;
    // Top-level tabs sit in a Scaffold with a drawer: show the menu button.
    final menu =
        onBack == null && (Scaffold.maybeOf(context)?.hasDrawer ?? false);
    return SizedBox(
      height: 64,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            if (onBack != null)
              WjIconButton(
                icon: LucideIcons.chevronLeft,
                label: 'Back',
                onPressed: onBack,
              )
            else if (menu)
              // Builder gives a context below the Scaffold for Scaffold.of.
              Builder(
                builder: (context) => WjIconButton(
                  icon: LucideIcons.menu,
                  label: 'Open menu',
                  onPressed: () => Scaffold.of(context).openDrawer(),
                ),
              ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  left: onBack == null && !menu ? 12 : 4,
                ),
                child: logo
                    ? const Align(
                        alignment: Alignment.centerLeft,
                        child: Wordmark(height: 30),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            title ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: WjText.title.copyWith(
                              fontSize: 24,
                              height: 28 / 24,
                              color: c.ink,
                            ),
                          ),
                          if (subtitle != null)
                            Text(
                              subtitle!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: WjText.caption.copyWith(color: c.ink2),
                            ),
                        ],
                      ),
              ),
            ),
            ...actions,
          ],
        ),
      ),
    );
  }
}

/// A soft blurred colour blob used in the hero and purple screens.
class Blob extends StatelessWidget {
  const Blob({
    super.key,
    required this.color,
    required this.size,
    this.blur = 48,
    this.width,
  });
  final Color color;
  final double size, blur;
  final double? width;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Container(
      width: width ?? size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size),
        gradient: RadialGradient(
          colors: [color, color.withValues(alpha: 0)],
          stops: const [.35, 1],
        ),
      ),
    ),
  );
}
