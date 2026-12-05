import 'package:flutter/material.dart';

/// ECHO palette: one brand colour (deep plum) throughout, in both modes,
/// with soft plum tints. Green, orange and gold keep their meanings
/// (care/safe, warning, star) and are not brand colours.
abstract final class EchoColors {
  /// The brand colour: buttons, selected states, icons, titles' accents.
  static const brand = Color(0xFF4A2340);
  static const brandDark = Color(0xFF351729);

  /// Soft plum tint: pills (e.g. "1 / 4"), selected fills, chips.
  static const tint = Color(0xFFF3E9EF);

  /// Card and outline-button borders.
  static const line = Color(0xFFE8D9E1);

  /// Very light tint for framed areas (illustration frame, muted cards).
  static const mist = Color(0xFFFCF8FA);

  /// Background behind the app frame on wide screens (laptops, desktops):
  /// near-black with a hint of plum, so the white phone-sized app stands
  /// out (like a product shot), with [pageGlow] softly behind the app.
  static const page = Color(0xFF171016);

  /// The soft plum glow behind the app on wide screens.
  static const pageGlow = Color(0xFF3A2236);

  /// Accent: title underline, highlights.
  static const orange = Color(0xFFF28C28);

  /// Warm tone for illustration placeholders.
  static const peach = Color(0xFFFDEBD8);

  /// Text.
  static const ink = Color(0xFF22161E);
  static const inkSoft = Color(0xFF6E5E68);

  /// Healthy / care / safe answers.
  static const care = Color(0xFF2E9E6B);

  /// Page background. Trying white; the earlier warm cream was
  /// Color(0xFFFBF7F1).
  static const background = Color(0xFFFFFFFF);

  /// The logo's own plum (assets/images/echo_logo.png), a little redder
  /// than [brand]; the app's name next to the logo uses it too.
  static const logo = Color(0xFF5F2040);
}

abstract final class EchoFonts {
  /// Body and UI text.
  static const body = 'Nunito';

  /// Big headings and the wordmark.
  static const display = 'Fraunces';

  /// Hand-lettered words in speech bubbles drawn in the pictures.
  static const bubble = 'ShantellSans';

  /// Ethiopic script for Amharic and Tigrinya.
  static const fallback = ['NotoSansEthiopic'];
}

/// Button label style. A button's text style replaces the theme's text
/// style rather than merging with it, so the font family must be repeated
/// here or labels fall back to the platform font.
TextStyle buttonText(double size, FontWeight weight) => TextStyle(
  fontFamily: EchoFonts.body,
  fontFamilyFallback: EchoFonts.fallback,
  fontSize: size,
  fontWeight: weight,
);

ThemeData echoTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: EchoColors.brand).copyWith(
    primary: EchoColors.brand,
    onPrimary: Colors.white,
    primaryContainer: EchoColors.tint,
    onPrimaryContainer: EchoColors.brandDark,
    secondary: EchoColors.orange,
    onSecondary: Colors.white,
    surface: Colors.white,
    onSurface: EchoColors.ink,
    onSurfaceVariant: EchoColors.inkSoft,
    outline: EchoColors.line,
    outlineVariant: EchoColors.line,
  );

  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: EchoFonts.body,
    // Amharic and Tigrinya (Ethiopic script) render from the bundled
    // Noto Sans Ethiopic, so they work offline on every device.
    fontFamilyFallback: EchoFonts.fallback,
  );
  final text = base.textTheme.apply(
    bodyColor: EchoColors.ink,
    displayColor: EchoColors.ink,
  );

  const pill = StadiumBorder();
  const buttonSize = Size(64, 54);

  return base.copyWith(
    scaffoldBackgroundColor: EchoColors.background,
    textTheme: text.copyWith(
      headlineSmall: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
      titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
      titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: buttonSize,
        shape: pill,
        backgroundColor: EchoColors.brand,
        foregroundColor: Colors.white,
        disabledBackgroundColor: EchoColors.tint,
        disabledForegroundColor: EchoColors.inkSoft,
        textStyle: buttonText(17, FontWeight.w800),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: buttonSize,
        shape: pill,
        backgroundColor: Colors.white,
        foregroundColor: EchoColors.brand,
        side: const BorderSide(color: EchoColors.line, width: 1.5),
        textStyle: buttonText(16, FontWeight.w700),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: EchoColors.brand,
        textStyle: buttonText(14.5, FontWeight.w700),
      ),
    ),
    cardTheme: const CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(24)),
        side: BorderSide(color: EchoColors.line, width: 1.5),
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      side: const BorderSide(color: EchoColors.brand, width: 2),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.white,
      showDragHandle: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    dividerTheme: const DividerThemeData(color: EchoColors.line),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: EchoColors.brand,
      linearTrackColor: EchoColors.tint,
      circularTrackColor: EchoColors.tint,
    ),
  );
}
