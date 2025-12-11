import 'package:flutter/material.dart';
import 'app_colors.dart';

ThemeData lightTheme() {
  // استعمل fromSeed ثم عدّل القيم اللي نحبها
  final base = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    brightness: Brightness.light,
  );

  final scheme = base.copyWith(
    primary: AppColors.primary,
    secondary: AppColors.accentBlue,
    surface: AppColors.background, // كان background، الآن surface
    onSurface: AppColors.textDark,  // كان onBackground
    error: const Color(0xFFEF4444),
    onError: Colors.white,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface, // بدلناها من background→surface
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
    ),
    cardTheme: CardThemeData( // <-- CardThemeData بدل CardTheme
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.grayBorder),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.grayBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.accentBlue, width: 1.5),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: scheme.surface,
      contentTextStyle: TextStyle(color: scheme.onSurface),
    ),
  );
}

ThemeData darkTheme() {
  final base = ColorScheme.fromSeed(
    seedColor: AppColors.dPrimary,
    brightness: Brightness.dark,
  );

  final scheme = base.copyWith(
    primary: AppColors.dPrimary,
    secondary: AppColors.dSecondary,
    surface: AppColors.dSurface,
    onSurface: AppColors.dOnSurface,
    error: const Color(0xFFF87171),
    onError: Colors.black,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      elevation: 0,
      centerTitle: true,
    ),
    cardTheme: CardThemeData( // <-- CardThemeData
      elevation: 0,
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.white.withOpacity(0.06)),
      ),
    ),
  );
}
