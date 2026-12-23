import 'package:flutter/material.dart';

import '../data/database.dart';

/// Every color of the app, once for dark and once for light.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.surface,
    required this.field,
    required this.text,
    required this.muted,
    required this.bar,
    required this.onBar,
    required this.error,
    required this.outline,
    required this.control,
    required this.accentTrack,
    required this.padGreen,
    required this.glowTop,
    required this.glowBottom,
    required this.surfaceOpacity,
    required this.sheetOpacity,
    required this.edgeTop,
    required this.edgeBottom,
  });

  static const dark = AppColors(
    background: Color(0xFF17393A),
    surface: Color(0xFF24504F),
    field: Color(0xFF2F6361),
    text: Color(0xFFF3EBDD),
    muted: Color(0xFFB9CFC9),
    bar: Color(0xFFF3EBDD),
    onBar: Color(0xFF1B2422),
    error: Color(0xFFFFB4A6),
    outline: Color(0xFF8FB0AB),
    control: accent,
    accentTrack: Color(0xFFB8873A),
    padGreen: Color(0xFF3F7F6B),
    glowTop: Color(0x803F827B),
    glowBottom: Color(0x737A4259),
    surfaceOpacity: 0.6,
    sheetOpacity: 0.78,
    edgeTop: Color(0x52FFFFFF),
    edgeBottom: Color(0x0FFFFFFF),
  );

  static const light = AppColors(
    background: Color(0xFFE3ECE8),
    surface: Color(0xFFFFFFFF),
    field: Color(0xFFCBDAD4),
    text: Color(0xFF15302F),
    muted: Color(0xFF3B5754),
    bar: Color(0xFF15302F),
    onBar: Color(0xFFF3EBDD),
    error: Color(0xFF9A2C22),
    outline: Color(0xFF5F807B),
    control: Color(0xFF8A5A00),
    accentTrack: Color(0xFFD39A3B),
    padGreen: Color(0xFF3A7863),
    glowTop: Color(0x8C8FC4B6),
    glowBottom: Color(0x66D9A3B1),
    surfaceOpacity: 0.82,
    sheetOpacity: 0.94,
    edgeTop: Color(0xF2FFFFFF),
    edgeBottom: Color(0x66FFFFFF),
  );

  // The same in both themes.
  static const accent = Color(0xFFF2BE5C);
  static const onAccent = Color(0xFF1B2422);
  static const danger = Color(0xFF8E2F2A);
  static const onColor = Color(0xFFFFFFFF);

  final Color background;
  final Color surface;
  final Color field;
  final Color text;
  final Color muted;
  final Color bar;
  final Color onBar;
  final Color error;
  final Color outline;

  /// Sliders, progress and selection rings. Plain gold is too pale on white.
  final Color control;
  final Color accentTrack;
  final Color padGreen;
  final Color glowTop;
  final Color glowBottom;
  final double surfaceOpacity;
  final double sheetOpacity;
  final Color edgeTop;
  final Color edgeBottom;

  Color pad(PadColor color) => switch (color) {
    PadColor.red => const Color(0xFFA8473F),
    PadColor.purple => const Color(0xFF7562A8),
    PadColor.blue => const Color(0xFF4C6F96),
    PadColor.green => padGreen,
  };

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) =>
      other == null || t < 0.5 ? this : other;
}

extension AppColorsContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}

/// Type scale. Colors come from the theme.
abstract final class AppText {
  static const _family = 'Alegreya Sans';

  static const title = TextStyle(
    fontFamily: 'Grenze Gotisch',
    fontSize: 40,
    letterSpacing: 0,
    height: 44 / 40,
    fontWeight: FontWeight.w600,
    fontVariations: [FontVariation('wght', 600)],
  );
  static const cardTitle = TextStyle(
    fontFamily: 'Grenze Gotisch',
    fontSize: 30,
    letterSpacing: 0,
    height: 34 / 30,
    fontWeight: FontWeight.w600,
    fontVariations: [FontVariation('wght', 600)],
  );
  static const heading = TextStyle(
    fontFamily: _family,
    fontSize: 21,
    letterSpacing: 0,
    height: 26 / 21,
    fontWeight: FontWeight.w800,
  );
  static const body = TextStyle(
    fontFamily: _family,
    fontSize: 17,
    letterSpacing: 0,
    height: 23 / 17,
    fontWeight: FontWeight.w500,
  );
  static const bodyStrong = TextStyle(
    fontFamily: _family,
    fontSize: 17,
    letterSpacing: 0,
    height: 23 / 17,
    fontWeight: FontWeight.w700,
  );
  static const button = TextStyle(
    fontFamily: _family,
    fontSize: 17,
    letterSpacing: 0,
    height: 22 / 17,
    fontWeight: FontWeight.w800,
  );
  static const label = TextStyle(
    fontFamily: _family,
    fontSize: 14,
    letterSpacing: 0,
    height: 17 / 14,
    fontWeight: FontWeight.w700,
  );
  static const small = TextStyle(
    fontFamily: _family,
    fontSize: 15,
    letterSpacing: 0,
    height: 20 / 15,
    fontWeight: FontWeight.w500,
  );
}

ThemeData buildTheme(Brightness brightness) {
  final c = brightness == Brightness.dark ? AppColors.dark : AppColors.light;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: AppColors.accent,
        brightness: brightness,
      ).copyWith(
        primary: c.control,
        surface: c.background,
        onSurface: c.text,
        onSurfaceVariant: c.muted,
        error: c.error,
        outline: c.outline,
      );
  return ThemeData(
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.background,
    fontFamily: AppText.body.fontFamily,
    extensions: [c],
    textTheme: TextTheme(
      bodyLarge: AppText.body,
      bodyMedium: AppText.body,
      bodySmall: AppText.small,
      titleLarge: AppText.heading,
      labelLarge: AppText.button,
    ).apply(bodyColor: c.text, displayColor: c.text),
    iconTheme: IconThemeData(color: c.text, size: 24),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: c.bar,
      contentTextStyle: AppText.body.copyWith(color: c.onBar),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    sliderTheme: SliderThemeData(
      trackHeight: 6,
      activeTrackColor: c.control,
      inactiveTrackColor: c.field,
      thumbColor: c.control,
      overlayColor: c.control.withValues(alpha: 0.16),
      thumbShape: const RoundSliderThumbShape(
        enabledThumbRadius: 11,
        elevation: 0,
      ),
      trackShape: const RoundedRectSliderTrackShape(),
    ),
  );
}
