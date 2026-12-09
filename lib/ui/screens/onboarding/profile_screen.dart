import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/app_controller.dart';
import '../../theme/wj_theme.dart';
import '../../widgets/ojo.dart';
import '../../widgets/ojo_puppet.dart';
import '../../widgets/wj_widgets.dart';

const _lines = {
  'idle': 'Psst. Over here!',
  'name': 'What should I call you?',
  'oops': 'Hmm, one more look?',
  'busy': 'Nice to meet you!',
};

/// Local profile (replaces the design's log-in screen: WIJIT has no accounts or network).
/// Only a first name is kept, in the app's private storage. "Continue as guest" skips it.
const _title = 'Join OJO in the corner.';
const _titleStyle = TextStyle(
  fontFamily: WjFonts.display,
  fontSize: 34,
  height: 38 / 34,
  color: Colors.white,
);
const _subtitle = 'Tell me what to call you, or continue as a guest.';
const _subtitleStyle = TextStyle(
  fontFamily: WjFonts.sans,
  fontFamilyFallback: WjFonts.sansFallback,
  fontSize: 16,
  height: 20 / 16,
  color: Color(0xBFFFFFFF), // white at 75%
);

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.onDone, this.onBack});
  final void Function(BuildContext context) onDone;
  final VoidCallback? onBack;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _name = TextEditingController();
  final _focus = FocusNode();
  String? _hint;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final app = AppScope.read(context);
    final n = _name.text.trim();
    if (n.isEmpty) {
      setState(() => _hint = 'What should OJO call you?');
      return;
    }
    final first = n.split(RegExp(r'\s+')).first;
    setState(() {
      _hint = null;
      _busy = true;
    });
    app.prefs.update((p) => p.profileName = first);
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    app.showToast("Hi $first! So happy you're here.", OjoPose.wave);
    widget.onDone(context);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wj;
    final mood = _busy
        ? 'busy'
        : _hint != null
        ? 'oops'
        : _focus.hasFocus
        ? 'name'
        : 'idle';
    final pose = _busy
        ? OjoPose.wave
        : (_focus.hasFocus || _hint != null)
        ? OjoPose.curious
        : OjoPose.neutral;
    return Scaffold(
      backgroundColor: WjColors.purple,
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          Positioned(
            left: -112,
            top: -96,
            child: Blob(
              color: WjColors.lavender.withValues(alpha: .45),
              size: 320,
            ),
          ),
          Positioned(
            right: -80,
            top: 160,
            child: Blob(
              color: const Color(0xFF8A6FD6).withValues(alpha: .5),
              size: 256,
            ),
          ),
          // The white sheet runs under the navigation bar (no purple strip).
          SafeArea(
            bottom: false,
            child: LayoutBuilder(
              builder: (context, box) {
                final headerWidth = (box.maxWidth - 190).clamp(140.0, 230.0);
                // The white sheet starts under the header, however the title
                // and subtitle wrap (narrow phones, large text); OJO and his
                // bubble sit on the sheet's top edge.
                final scaler = MediaQuery.textScalerOf(context);
                double tall(String text, TextStyle style) => (TextPainter(
                  text: TextSpan(text: text, style: style),
                  textDirection: TextDirection.ltr,
                  textScaler: scaler,
                )..layout(maxWidth: headerWidth)).height;
                final sheetTop = math.max(
                  210.0,
                  64 +
                      tall(_title, _titleStyle) +
                      10 +
                      tall(_subtitle, _subtitleStyle) +
                      20,
                );
                return Stack(
                  children: [
                    Positioned(
                      left: 24,
                      top: 8,
                      child: GestureDetector(
                        onTap: widget.onBack,
                        child: const Padding(
                          padding: EdgeInsets.all(4),
                          child: Wordmark(white: true, height: 28),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 28,
                      top: 64,
                      width: headerWidth,
                      child: Appear(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(_title, style: _titleStyle),
                            const SizedBox(height: 10),
                            const Text(_subtitle, style: _subtitleStyle),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      right: 18,
                      top: sheetTop - 110,
                      child: IgnorePointer(
                        child: OjoPuppet(
                          pose: pose,
                          size: 140,
                          bounceKey: pose,
                        ),
                      ),
                    ),
                    Positioned(
                      right: 34,
                      top: sheetTop - 166,
                      child: IgnorePointer(
                        child: Appear(
                          key: ValueKey(mood),
                          pop: true,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(16),
                                topRight: Radius.circular(16),
                                bottomLeft: Radius.circular(16),
                                bottomRight: Radius.circular(6),
                              ),
                              boxShadow: WjColors.light.lift,
                            ),
                            child: Text(
                              _lines[mood]!,
                              style: WjText.label.copyWith(
                                fontSize: 14,
                                color: WjColors.night,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      top: sheetTop,
                      child: Container(
                        decoration: BoxDecoration(
                          color: c.bg,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(36),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(
                                0xFF140A32,
                              ).withValues(alpha: .6),
                              blurRadius: 60,
                              spreadRadius: -30,
                              offset: const Offset(0, -24),
                            ),
                          ],
                        ),
                        child: ListView(
                          padding: EdgeInsets.fromLTRB(
                            24,
                            32,
                            24,
                            16 + MediaQuery.paddingOf(context).bottom,
                          ),
                          children: [
                            _NameField(
                              controller: _name,
                              focus: _focus,
                              onSubmitted: (_) => _save(),
                            ),
                            SizedBox(
                              height: 32,
                              child: Padding(
                                padding: const EdgeInsets.only(left: 4, top: 8),
                                child: AnimatedOpacity(
                                  duration: const Duration(milliseconds: 200),
                                  opacity: _hint == null ? 0 : 1,
                                  child: Text(
                                    _hint ?? '',
                                    style: WjText.caption.copyWith(
                                      fontWeight: FontWeight.w500,
                                      color: c.primary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            PressScale(
                              scale: .98,
                              onTap: _busy ? null : _save,
                              semanticLabel: 'Save my name',
                              child: Container(
                                height: 60,
                                padding: const EdgeInsets.only(
                                  left: 28,
                                  right: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: c.primary,
                                  borderRadius: BorderRadius.circular(30),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(
                                        0xFF655497,
                                      ).withValues(alpha: .85),
                                      blurRadius: 30,
                                      spreadRadius: -14,
                                      offset: const Offset(0, 16),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'Save my name',
                                        style: WjText.label.copyWith(
                                          fontSize: 17,
                                          color: c.onPrimary,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        color: c.onPrimary,
                                        shape: BoxShape.circle,
                                      ),
                                      child: _busy
                                          ? Padding(
                                              padding: const EdgeInsets.all(12),
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2.4,
                                                color: c.primary,
                                              ),
                                            )
                                          : Icon(
                                              LucideIcons.arrowRight,
                                              size: 20,
                                              color: c.primary,
                                            ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Divider(color: c.line, height: 1),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    child: Text(
                                      'or',
                                      style: WjText.caption.copyWith(
                                        color: c.ink3,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Divider(color: c.line, height: 1),
                                  ),
                                ],
                              ),
                            ),
                            PressScale(
                              scale: .98,
                              onTap: _busy
                                  ? null
                                  : () => widget.onDone(context),
                              semanticLabel: 'Continue as guest',
                              child: Container(
                                height: 56,
                                decoration: BoxDecoration(
                                  color: c.surface,
                                  borderRadius: BorderRadius.circular(28),
                                  border: Border.all(color: c.line),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      LucideIcons.userRound,
                                      size: 17,
                                      color: c.primary,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Continue as guest',
                                      style: WjText.label.copyWith(
                                        color: c.ink,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(LucideIcons.lock, size: 14, color: c.ink2),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    'Your name stays on this phone.',
                                    textAlign: TextAlign.center,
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
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Two-line field: small label above the value, soft fill that lifts on focus.
class _NameField extends StatelessWidget {
  const _NameField({
    required this.controller,
    required this.focus,
    required this.onSubmitted,
  });
  final TextEditingController controller;
  final FocusNode focus;
  final ValueChanged<String> onSubmitted;

  @override
  Widget build(BuildContext context) {
    final c = context.wj;
    final on = focus.hasFocus;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      height: 64,
      padding: const EdgeInsets.only(left: 20, right: 4),
      decoration: BoxDecoration(
        color: on ? c.surface : c.surface2,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: on ? c.lav : Colors.transparent, width: 2),
        boxShadow: on
            ? [
                BoxShadow(
                  color: const Color(0xFF655497).withValues(alpha: .55),
                  blurRadius: 28,
                  spreadRadius: -14,
                  offset: const Offset(0, 12),
                ),
              ]
            : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'YOUR NAME',
            style: WjText.overline.copyWith(
              fontSize: 11,
              color: on ? c.primary : c.ink3,
            ),
          ),
          TextField(
            controller: controller,
            focusNode: focus,
            onSubmitted: onSubmitted,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.givenName],
            style: WjText.body.copyWith(color: c.ink),
            decoration: InputDecoration.collapsed(
              hintText: 'Alex',
              hintStyle: WjText.body.copyWith(
                color: c.ink3.withValues(alpha: .7),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
