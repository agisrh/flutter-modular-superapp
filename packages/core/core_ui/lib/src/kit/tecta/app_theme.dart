import 'package:flutter/material.dart';
import 'package:tecta_ui/tecta_ui.dart';

/// Application theme builder backed by [TcTheme].
abstract final class AppTheme {
  /// Builds base [ThemeData] using the active UI kit.
  static ThemeData build({
    required Brightness brightness,
    Color? primaryColor,
    Color? secondaryColor,
  }) {
    return TcTheme.buildTheme(
      brightness: brightness,
      primaryColor: primaryColor,
      secondaryColor: secondaryColor,
    );
  }
}
