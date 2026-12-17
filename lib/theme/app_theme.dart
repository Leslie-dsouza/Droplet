import 'package:flutter/material.dart';

class AppTheme {
  static const navy = Color(0xFF06152E);
  static const navy2 = Color(0xFF0B2040);
  static const card = Color(0xFF102A4A);
  static const cyan = Color(0xFF49C8FF);
  static const blue = Color(0xFF238BFF);
  static const white = Colors.white;

  static ThemeData get darkTheme {
    final scheme = ColorScheme.fromSeed(
      seedColor: cyan,
      brightness: Brightness.dark,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: navy,
      colorScheme: scheme.copyWith(
        primary: cyan,
        secondary: blue,
        surface: card,
      ),
      fontFamily: 'Arial',
      appBarTheme: const AppBarTheme(
        backgroundColor: navy,
        foregroundColor: white,
        elevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xFF081B35),
        indicatorColor: cyan.withValues(alpha: 0.18),
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: cyan,
        thumbColor: cyan,
        inactiveTrackColor: Colors.white12,
        overlayColor: cyan.withValues(alpha: 0.12),
      ),
    );
  }
}
