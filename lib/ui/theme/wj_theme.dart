import 'package:flutter/material.dart';

/// WIJIT design tokens, copied from the Assets team's Figma Make style system
/// (`:root` / `.dark` CSS variables). Read them with `context.wj`.
@immutable
class WjColors extends ThemeExtension<WjColors> {
  const WjColors({
    required this.bg,
    required this.surface,
    required this.surface2,
    required this.tint,
    required this.tint2,
    required this.lav,
    required this.primary,
    required this.primaryStrong,
    required this.onPrimary,
    required this.ink,
    required this.ink2,
    required this.ink3,
    required this.line,
    required this.glass,
    required this.shadow,
    required this.isDark,
  });

  // Brand constants (same in both themes).
  static const purple = Color(0xFF655497);
  static const purpleDeep = Color(0xFF4C3E7E);
  static const lavender = Color(0xFFB9A4EA);
  static const lilac = Color(0xFFD9C9F7);
  static const night = Color(0xFF1E1A27);

  static const light = WjColors(
    bg: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    surface2: Color(0xFFF4F2F8),
    tint: Color(0xFFF0E9FC),
    tint2: Color(0xFFDDD0F8),
    lav: Color(0xFFB9A4EA),
    primary: Color(0xFF655497),
    primaryStrong: Color(0xFF4C3E7E),
    onPrimary: Color(0xFFFFFFFF),
    ink: Color(0xFF1E1A27),
    ink2: Color(0xFF574F66),
    ink3: Color(0xFF7C748A),
    line: Color(0x21655497),
    glass: Color(0xDBFFFFFF),
    shadow: Color(0xFF3C286E),
    isDark: false,
  );

  static const dark = WjColors(
    bg: Color(0xFF14101D),
    surface: Color(0xFF1F1A2C),
    surface2: Color(0xFF2A2339),
    tint: Color(0xFF2C2442),
    tint2: Color(0xFF41366A),
    lav: Color(0xFFB9A4EA),
    primary: Color(0xFFC3B0F0),
    primaryStrong: Color(0xFFDDD0F8),
    onPrimary: Color(0xFF1E1A27),
    ink: Color(0xFFF6F0FF),
    ink2: Color(0xFFC6BCD9),
    ink3: Color(0xFF9A90AD),
    line: Color(0x1FD9C9F7),
    glass: Color(0xDB1F1A2C),
    shadow: Color(0xFF000000),
    isDark: true,
  );

  final Color bg, surface, surface2, tint, tint2, lav;
  final Color primary, primaryStrong, onPrimary;
  final Color ink, ink2, ink3, line, glass, shadow;
  final bool isDark;

  /// Text colour on a tint chip: primary-strong in light, ink in dark.
  Color get onTint => isDark ? ink : primaryStrong;

  /// `shadow-soft` from the design.
  List<BoxShadow> get soft => [
    BoxShadow(
      color: shadow.withValues(alpha: .06),
      blurRadius: 2,
      offset: const Offset(0, 1),
    ),
    BoxShadow(
      color: shadow.withValues(alpha: .22),
      blurRadius: 28,
      spreadRadius: -12,
      offset: const Offset(0, 10),
    ),
  ];

  /// `shadow-lift` from the design.
  List<BoxShadow> get lift => [
    BoxShadow(
      color: shadow.withValues(alpha: .08),
      blurRadius: 6,
      offset: const Offset(0, 2),
    ),
    BoxShadow(
      color: shadow.withValues(alpha: .32),
      blurRadius: 44,
      spreadRadius: -16,
      offset: const Offset(0, 22),
    ),
  ];

  /// The glow under primary buttons.
  List<BoxShadow> get primaryGlow => [
    BoxShadow(
      color: const Color(0xFF655497).withValues(alpha: .7),
      blurRadius: 20,
      spreadRadius: -8,
      offset: const Offset(0, 8),
    ),
  ];

  @override
  WjColors copyWith() => this;

  @override
  WjColors lerp(WjColors? other, double t) =>
      t < .5 || other == null ? this : other;
}

/// Font families bundled in `assets/fonts/`.
abstract final class WjFonts {
  static const display = 'Concert One';
  static const sans = 'Sinar Grotesk';

  /// The Sinar Grotesk files we have (a trial, personal use only) carry just 74
  /// characters, so missing ones such as `:` `'` `·` `–` come from Barlow Semi
  /// Condensed (OFL), a close match, instead of Android's default font.
  static const sansFallback = ['Barlow Semi Condensed'];
}

/// Type scale (`t-*` classes in the design).
abstract final class WjText {
  static const display = TextStyle(
    fontFamily: WjFonts.display,
    fontSize: 40,
    height: 44 / 40,
    letterSpacing: -.2,
  );
  static const titleLg = TextStyle(
    fontFamily: WjFonts.display,
    fontSize: 30,
    height: 34 / 30,
  );
  static const title = TextStyle(
    fontFamily: WjFonts.display,
    fontSize: 22,
    height: 26 / 22,
  );
  static const subhead = TextStyle(
    fontFamily: WjFonts.sans,
    fontFamilyFallback: WjFonts.sansFallback,
    fontSize: 19,
    height: 23 / 19,
    fontWeight: FontWeight.w600,
  );
  static const body = TextStyle(
    fontFamily: WjFonts.sans,
    fontFamilyFallback: WjFonts.sansFallback,
    fontSize: 17,
    height: 23 / 17,
    fontWeight: FontWeight.w400,
  );
  static const label = TextStyle(
    fontFamily: WjFonts.sans,
    fontFamilyFallback: WjFonts.sansFallback,
    fontSize: 15.5,
    height: 19 / 15.5,
    fontWeight: FontWeight.w500,
    letterSpacing: .155,
  );
  static const caption = TextStyle(
    fontFamily: WjFonts.sans,
    fontFamilyFallback: WjFonts.sansFallback,
    fontSize: 14,
    height: 18 / 14,
    fontWeight: FontWeight.w400,
  );
  static const overline = TextStyle(
    fontFamily: WjFonts.sans,
    fontFamilyFallback: WjFonts.sansFallback,
    fontSize: 12.5,
    height: 16 / 12.5,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.125,
  );
}

extension WjContext on BuildContext {
  WjColors get wj => Theme.of(this).extension<WjColors>() ?? WjColors.light;
}

/// Builds the Material theme for one palette.
ThemeData buildWjTheme(WjColors c) {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: WjColors.purple,
        brightness: c.isDark ? Brightness.dark : Brightness.light,
      ).copyWith(
        primary: c.primary,
        onPrimary: c.onPrimary,
        surface: c.surface,
        onSurface: c.ink,
      );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.bg,
    fontFamily: WjFonts.sans,
    fontFamilyFallback: WjFonts.sansFallback,
    extensions: [c],
    splashFactory: InkSparkle.splashFactory,
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: c.primary,
      selectionColor: c.lav.withValues(alpha: .4),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: c.isDark ? WjColors.lilac : WjColors.night,
      contentTextStyle: WjText.label.copyWith(
        color: c.isDark ? WjColors.night : Colors.white,
      ),
      shape: const StadiumBorder(),
    ),
  );
}

/// Standard easing curves from the design.
abstract final class WjCurves {
  static const screenIn = Cubic(.2, .8, .2, 1);
  static const sheetUp = Cubic(.2, .85, .25, 1);
  static const pop = Cubic(.3, .8, .3, 1);
  static const springy = Cubic(.3, 1.4, .5, 1);
  static const peekIn = Cubic(.3, 1.3, .5, 1);
}
