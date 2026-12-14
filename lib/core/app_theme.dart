import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const navy = Color(0xFF10243A);
  static const navyDeep = Color(0xFF0A1929);
  static const turquoise = Color(0xFF12C7D9);
  static const turquoiseDark = Color(0xFF087C89);
  static const background = Color(0xFFF4F8FB);
  static const muted = Color(0xFF627487);
  static const line = Color(0xFFE1E8EF);
  static const white = Color(0xFFFFFFFF);
}

abstract final class AppTheme {
  static ThemeData get light {
    final ColorScheme colors =
        ColorScheme.fromSeed(
          seedColor: AppColors.navy,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppColors.navy,
          onPrimary: AppColors.white,
          secondary: AppColors.turquoise,
          onSecondary: AppColors.navy,
          surface: AppColors.white,
          onSurface: AppColors.navy,
          error: const Color(0xFFB3261E),
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colors,
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.navy,
        centerTitle: false,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: AppColors.turquoiseDark,
            width: 2,
          ),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
