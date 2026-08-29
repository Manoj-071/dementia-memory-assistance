import 'package:flutter/material.dart';

/// Elderly-friendly base: large tap targets, high contrast, no reliance on color alone.
/// ASHA/caregiver screens use this too so the whole app reads consistently.
class AppTheme {
  AppTheme._();

  static const Color primary = Color(0xFF2E6F5E);
  static const Color accent = Color(0xFFDD8A3D);
  static const Color danger = Color(0xFFB3411E);
  static const Color surface = Color(0xFFFAF7F0);

  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: primary, surface: surface),
      scaffoldBackgroundColor: surface,
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(fontSizeFactor: 1.05),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(64, 56),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
