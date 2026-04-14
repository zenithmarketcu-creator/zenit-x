import 'package:flutter/material.dart';

class ZenitColors {
  static const primary = Color(0xFF0D8A6A);       // teal/verde esmeralda
  static const primaryDark = Color(0xFF076E53);
  static const primaryLight = Color(0xFF1BB585);
  static const accent = Color(0xFFE8A020);         // dorado para CTA publicar
  static const accentDark = Color(0xFFC88010);
  static const background = Color(0xFFF5F5F0);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceVariant = Color(0xFFF0EFE8);
  static const onPrimary = Color(0xFFFFFFFF);
  static const onBackground = Color(0xFF1A1A18);
  static const onSurface = Color(0xFF1A1A18);
  static const textSecondary = Color(0xFF6B6B65);
  static const textTertiary = Color(0xFF9B9B95);
  static const border = Color(0xFFE0DFD8);
  static const success = Color(0xFF2ECC71);
  static const warning = Color(0xFFF39C12);
  static const error = Color(0xFFE74C3C);
  static const available = Color(0xFF27AE60);
  static const reserved = Color(0xFFF39C12);
  static const sold = Color(0xFFE74C3C);
}

class ZenitTheme {
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.light(
      primary: ZenitColors.primary,
      onPrimary: ZenitColors.onPrimary,
      secondary: ZenitColors.accent,
      onSecondary: ZenitColors.onPrimary,
      background: ZenitColors.background,
      surface: ZenitColors.surface,
      onBackground: ZenitColors.onBackground,
      onSurface: ZenitColors.onSurface,
      error: ZenitColors.error,
    ),
    scaffoldBackgroundColor: ZenitColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: ZenitColors.primary,
      foregroundColor: ZenitColors.onPrimary,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: 'Nunito',
        fontSize: 22,
        fontWeight: FontWeight.w800,
        color: ZenitColors.onPrimary,
        letterSpacing: -0.5,
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: ZenitColors.surface,
      selectedItemColor: ZenitColors.primary,
      unselectedItemColor: ZenitColors.textTertiary,
      elevation: 12,
      type: BottomNavigationBarType.fixed,
    ),
    cardTheme: CardThemeData(
      color: ZenitColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: ZenitColors.border, width: 1),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: ZenitColors.primary,
        foregroundColor: ZenitColors.onPrimary,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(
          fontFamily: 'Nunito',
          fontWeight: FontWeight.w700,
          fontSize: 15,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: ZenitColors.primary,
        side: const BorderSide(color: ZenitColors.primary, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(
          fontFamily: 'Nunito',
          fontWeight: FontWeight.w700,
          fontSize: 15,
        ),
      ),
    ),
    textTheme: const TextTheme(
      displayLarge: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, color: ZenitColors.onBackground),
      displayMedium: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, color: ZenitColors.onBackground),
      headlineLarge: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700, color: ZenitColors.onBackground),
      headlineMedium: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700, color: ZenitColors.onBackground),
      headlineSmall: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700, color: ZenitColors.onBackground),
      titleLarge: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700, color: ZenitColors.onBackground),
      titleMedium: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w600, color: ZenitColors.onBackground),
      bodyLarge: TextStyle(fontFamily: 'Nunito', color: ZenitColors.onBackground),
      bodyMedium: TextStyle(fontFamily: 'Nunito', color: ZenitColors.onBackground),
      bodySmall: TextStyle(fontFamily: 'Nunito', color: ZenitColors.textSecondary),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: ZenitColors.surfaceVariant,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: ZenitColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: ZenitColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: ZenitColors.primary, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: ZenitColors.surfaceVariant,
      selectedColor: ZenitColors.primary.withOpacity(0.15),
      labelStyle: const TextStyle(fontFamily: 'Nunito', fontSize: 13),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      side: const BorderSide(color: ZenitColors.border),
    ),
  );
}
