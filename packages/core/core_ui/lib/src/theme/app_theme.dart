import 'app_colors.dart';
import 'app_typography.dart';
import 'theme_extensions.dart';
import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        surface: AppColors.surface,
        error: AppColors.error,
        brightness: Brightness.light,
      ),
      textTheme: AppTypography.textTheme,
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        elevation: 0,
        centerTitle: true,
      ),
      extensions: [
        const AppCustomColors(
          success: AppColors.success,
          warning: AppColors.warning,
          info: AppColors.info,
          brandOrange: AppColors.secondary,
        ),
      ],
    );
  }

  static ThemeData get dark {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.dark,
        primary: AppColors.primary,
        secondary: AppColors.secondary,
      ),
      textTheme: AppTypography.textTheme.apply(
        bodyColor: AppColors.grey100,
        displayColor: AppColors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.grey900,
        foregroundColor: AppColors.white,
        elevation: 0,
        centerTitle: true,
      ),
      extensions: [
        const AppCustomColors(
          success: AppColors.success,
          warning: AppColors.warning,
          info: AppColors.info,
          brandOrange: AppColors.secondary,
        ),
      ],
    );
  }
}
