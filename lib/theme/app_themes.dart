import 'package:flutter/material.dart';

import 'app_palette.dart';

/// Colors of a palette that have no slot in [ColorScheme].
@immutable
class AppSkin extends ThemeExtension<AppSkin> {
  const AppSkin({
    required this.colors,
    required this.hero,
    required this.heroForeground,
    required this.pattern,
    required this.ok,
    required this.bad,
    required this.warn,
  });

  final PaletteColors colors;
  final List<Color> hero;
  final Color heroForeground;
  final HeroPattern pattern;

  /// Status colors stay the same in every theme so they are never mistaken.
  final Color ok;
  final Color bad;
  final Color warn;

  @override
  AppSkin copyWith() => this;

  @override
  AppSkin lerp(AppSkin? other, double t) =>
      other == null || t < 0.5 ? this : other;
}

ThemeData buildAppTheme(AppPalette palette, Brightness brightness) {
  final c = palette.colors(brightness);
  final isDark = brightness == Brightness.dark;
  final bad = isDark ? const Color(0xFFF87171) : const Color(0xFFC02626);
  final scheme = ColorScheme.fromSeed(
    seedColor: c.accent,
    brightness: brightness,
  ).copyWith(
    primary: c.accent,
    onPrimary: c.onAccent,
    primaryContainer: c.soft,
    onPrimaryContainer: c.accent,
    secondaryContainer: c.soft,
    onSecondaryContainer: c.accent,
    surface: c.card,
    onSurface: c.fg,
    onSurfaceVariant: c.sub,
    outline: c.sub,
    outlineVariant: c.line,
    error: bad,
  );
  final base = ThemeData(colorScheme: scheme);
  final radius = BorderRadius.circular(16);
  OutlineInputBorder border(Color color) => OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: color),
      );

  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: c.bg,
    textTheme: base.textTheme.apply(bodyColor: c.fg, displayColor: c.fg),
    appBarTheme: AppBarTheme(backgroundColor: c.bg, foregroundColor: c.fg),
    cardTheme: CardThemeData(
      color: c.card,
      elevation: 2,
      shadowColor: c.accent.withValues(alpha: 0.25),
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: palette.isPremium ? BorderSide(color: c.line) : BorderSide.none,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.card,
      border: border(c.sub),
      enabledBorder: border(c.line),
      focusedBorder: border(c.accent),
    ),
    dialogTheme: DialogThemeData(backgroundColor: c.card),
    bottomSheetTheme: BottomSheetThemeData(backgroundColor: c.card),
    extensions: [
      AppSkin(
        colors: c,
        hero: palette.hero,
        heroForeground: palette.heroForeground,
        pattern: palette.pattern,
        ok: isDark ? const Color(0xFF4ADE80) : const Color(0xFF0F7A37),
        bad: bad,
        warn: isDark ? const Color(0xFFFBBF24) : const Color(0xFF8A5A00),
      ),
    ],
  );
}
