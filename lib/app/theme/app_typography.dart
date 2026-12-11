import 'package:material_ui/material_ui.dart';

abstract final class AppTypography {
  static const family = 'Plus Jakarta Sans';

  static TextTheme textTheme(Color onSurface, Color muted) {
    return TextTheme(
      displaySmall: TextStyle(
        fontFamily: family,
        fontWeight: FontWeight.w700,
        fontSize: 32,
        height: 1.15,
        letterSpacing: -0.6,
        color: onSurface,
      ),
      headlineMedium: TextStyle(
        fontFamily: family,
        fontWeight: FontWeight.w700,
        fontSize: 24,
        height: 1.2,
        letterSpacing: -0.4,
        color: onSurface,
      ),
      headlineSmall: TextStyle(
        fontFamily: family,
        fontWeight: FontWeight.w600,
        fontSize: 20,
        height: 1.25,
        letterSpacing: -0.2,
        color: onSurface,
      ),
      titleLarge: TextStyle(
        fontFamily: family,
        fontWeight: FontWeight.w600,
        fontSize: 18,
        height: 1.3,
        color: onSurface,
      ),
      titleMedium: TextStyle(
        fontFamily: family,
        fontWeight: FontWeight.w600,
        fontSize: 16,
        height: 1.35,
        color: onSurface,
      ),
      titleSmall: TextStyle(
        fontFamily: family,
        fontWeight: FontWeight.w600,
        fontSize: 14,
        height: 1.35,
        color: onSurface,
      ),
      bodyLarge: TextStyle(
        fontFamily: family,
        fontWeight: FontWeight.w400,
        fontSize: 16,
        height: 1.5,
        color: onSurface,
      ),
      bodyMedium: TextStyle(
        fontFamily: family,
        fontWeight: FontWeight.w400,
        fontSize: 14,
        height: 1.5,
        color: onSurface,
      ),
      bodySmall: TextStyle(
        fontFamily: family,
        fontWeight: FontWeight.w400,
        fontSize: 12,
        height: 1.45,
        color: muted,
      ),
      labelLarge: TextStyle(
        fontFamily: family,
        fontWeight: FontWeight.w600,
        fontSize: 14,
        height: 1.2,
        color: onSurface,
      ),
      labelMedium: TextStyle(
        fontFamily: family,
        fontWeight: FontWeight.w600,
        fontSize: 12,
        height: 1.2,
        letterSpacing: 0.1,
        color: muted,
      ),
    );
  }
}
