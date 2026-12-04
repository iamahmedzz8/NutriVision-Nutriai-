
import 'package:flutter/material.dart';

class DarkTheme {
  DarkTheme._();

  static const Color background = Color(0xFF0F1412);
  static const Color surface = Color(0xFF191F1C);
  static const Color primary = Color(0xFF0B6B4F);
  static const Color aiPurple = Color(0xFF6B5CE7);
  static const Color hydrationBlue = Color(0xFF3B82C4);
  static const Color accentOrange = Color(0xFFE8812A);
  static const Color primaryText = Color(0xFFF7F4EE);
  static const Color secondaryText = Color(0xFFA5AEA8);
  static const Color border = Color(0xFF303A34);

  static ThemeData get theme => forLocale(
    const Locale('en'),
  );

  static ThemeData forLocale(Locale locale) {
    final fontFamily =
    locale.languageCode == 'ar'
        ? 'Cairo'
        : 'Manrope';

    final colorScheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: Brightness.dark,

      primary: primary,
      onPrimary: Colors.white,

      secondary: aiPurple,
      tertiary: hydrationBlue,

      surface: surface,
      onSurface: primaryText,

      onSurfaceVariant: secondaryText,
      outline: border,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      fontFamily: fontFamily,

      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        foregroundColor: primaryText,
        elevation: 0,
        centerTitle: false,
      ),

      textTheme: TextTheme(
        displayLarge: TextStyle(
          fontFamily: fontFamily,
          fontSize: 36,
          fontWeight: FontWeight.bold,
          color: primaryText,
        ),

        displayMedium: TextStyle(
          fontFamily: fontFamily,
          fontSize: 30,
          fontWeight: FontWeight.bold,
          color: primaryText,
        ),

        headlineLarge: TextStyle(
          fontFamily: fontFamily,
          fontSize: 26,
          fontWeight: FontWeight.bold,
          color: primaryText,
        ),

        headlineMedium: TextStyle(
          fontFamily: fontFamily,
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: primaryText,
        ),

        titleLarge: TextStyle(
          fontFamily: fontFamily,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: primaryText,
        ),

        bodyLarge: TextStyle(
          fontFamily: fontFamily,
          fontSize: 16,
          color: primaryText,
        ),

        bodyMedium: TextStyle(
          fontFamily: fontFamily,
          fontSize: 14,
          color: secondaryText,
        ),

        labelLarge: TextStyle(
          fontFamily: fontFamily,
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: primaryText,
        ),
      ),

      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: border),
        ),
      ),

      dividerTheme: const DividerThemeData(
        color: border,
        thickness: 1,
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),

      // Consistent FilledButton colors in dark mode.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,

          disabledBackgroundColor: border,
          disabledForegroundColor: secondaryText,

          minimumSize: const Size(0, 52),

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: border,
          ),
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: border,
          ),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: primary,
          ),
        ),
      ),
    );
  }
}
