import 'package:flutter/material.dart';

extension ColorSchemeValues on Color {
  Color withValues({int? alpha, int? red, int? green, int? blue}) {
    int componentFromDouble(double v) => (v * 255.0).round() & 0xff;

    final int currA = alpha ?? componentFromDouble(a);
    final int currR = red ?? componentFromDouble(r);
    final int currG = green ?? componentFromDouble(g);
    final int currB = blue ?? componentFromDouble(b);
    return Color.fromARGB(currA, currR, currG, currB);
  }
}

class AppTheme {
  static const Color _lightSeedColor = Color(0xFF0069C0);
  static const Color _darkSeedColor = Color(0xFF0069C0);

  static ColorScheme defaultLightScheme() {
    return ColorScheme.fromSeed(
      seedColor: _lightSeedColor,
      brightness: Brightness.light,
    );
  }

  static ColorScheme defaultDarkScheme() {
    return ColorScheme.fromSeed(
      seedColor: _darkSeedColor,
      brightness: Brightness.dark,
    );
  }

  static ThemeData themeFromScheme(ColorScheme colorScheme) {
    final baseTheme = ThemeData.from(
      colorScheme: colorScheme,
      useMaterial3: true,
    );

    return baseTheme.copyWith(
      cardTheme: baseTheme.cardTheme.copyWith(
        elevation: 1.0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.0),
        ),
      ),
      appBarTheme: baseTheme.appBarTheme.copyWith(
        backgroundColor: colorScheme.surfaceContainer,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
      ),
      navigationBarTheme: baseTheme.navigationBarTheme.copyWith(
        backgroundColor: colorScheme.surfaceContainer,
        indicatorColor: colorScheme.secondaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return TextStyle(
              fontSize: 12,
              color: colorScheme.onSecondaryContainer,
              fontWeight: FontWeight.bold,
            );
          }
          return TextStyle(fontSize: 12, color: colorScheme.onSurfaceVariant);
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        ),
      ),
      // Centralized switch theme so toggles (e.g. Pengingat Harian) are
      // consistent between light and dark modes and driven by the
      // provided ColorScheme.
      switchTheme: _switchThemeFromScheme(colorScheme),
    );
  }

  // Build a SwitchThemeData from a ColorScheme so switch thumb and track
  // colors are consistent and easy to adjust in one place.
  static SwitchThemeData _switchThemeFromScheme(ColorScheme cs) {
    return SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return cs.primary;
        }
        return cs.surface;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return cs.primaryContainer.withValues(alpha: 0x80);
        }
        return cs.onSurface.withValues(alpha: 0x20);
      }),
    );
  }
}
