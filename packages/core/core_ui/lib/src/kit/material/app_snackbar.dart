import 'package:flutter/material.dart';
import '../../colors/app_colors.dart';
import '../app_snackbar_variant.dart';

/// Snackbar component implemented using pure Flutter Material widgets.
abstract final class AppSnackbar {
  static void show(
    BuildContext context, {
    required String message,
    AppSnackbarVariant variant = AppSnackbarVariant.info,
    Duration? duration,
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();

    Color backgroundColor;
    switch (variant) {
      case AppSnackbarVariant.info:
        backgroundColor = AppColors.brand.blue;
        break;
      case AppSnackbarVariant.success:
        backgroundColor = AppColors.green.main;
        break;
      case AppSnackbarVariant.warning:
        backgroundColor = AppColors.orange.main;
        break;
      case AppSnackbarVariant.error:
        backgroundColor = AppColors.red.main;
        break;
    }

    messenger.showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: backgroundColor,
        duration: duration ?? const Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
