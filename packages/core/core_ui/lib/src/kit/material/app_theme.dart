import 'package:flutter/material.dart';
import '../../colors/app_colors.dart';

/// Application theme builder implemented using standard Material Design 3.
abstract final class AppTheme {
  /// Builds base [ThemeData] using the Material UI kit.
  static ThemeData build({
    required Brightness brightness,
    Color? primaryColor,
    Color? secondaryColor,
  }) {
    final seed = primaryColor ?? AppColors.brand.blue;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
      primary: primaryColor,
      secondary: secondaryColor,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      primaryColor: primaryColor,
      scaffoldBackgroundColor:
          brightness == Brightness.light ? AppColors.surface.canvas : null,
    );
  }
}
