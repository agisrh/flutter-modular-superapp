import 'package:flutter/material.dart';

class AppCustomColors extends ThemeExtension<AppCustomColors> {
  final Color? success;
  final Color? warning;
  final Color? info;
  final Color? brandOrange;

  const AppCustomColors({
    required this.success,
    required this.warning,
    required this.info,
    required this.brandOrange,
  });

  @override
  AppCustomColors copyWith({
    Color? success,
    Color? warning,
    Color? info,
    Color? brandOrange,
  }) {
    return AppCustomColors(
      success: success ?? this.success,
      warning: warning ?? this.warning,
      info: info ?? this.info,
      brandOrange: brandOrange ?? this.brandOrange,
    );
  }

  @override
  AppCustomColors lerp(ThemeExtension<AppCustomColors>? other, double t) {
    if (other is! AppCustomColors) return this;
    return AppCustomColors(
      success: Color.lerp(success, other.success, t),
      warning: Color.lerp(warning, other.warning, t),
      info: Color.lerp(info, other.info, t),
      brandOrange: Color.lerp(brandOrange, other.brandOrange, t),
    );
  }
}

// Global accessor for convenience
extension AppThemeExtension on ThemeData {
  AppCustomColors get customColors => extension<AppCustomColors>()!;
}
