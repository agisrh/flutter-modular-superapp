import 'package:flutter/material.dart';
import 'package:tecta_ui/tecta_ui.dart';
import '../app_snackbar_variant.dart';

/// Snackbar component backed by [TcSnackbar].
abstract final class AppSnackbar {
  static void show(
    BuildContext context, {
    required String message,
    AppSnackbarVariant variant = AppSnackbarVariant.info,
    Duration? duration,
  }) {
    if (duration != null) {
      TcSnackbar.show(
        context,
        message: message,
        variant: _toTcVariant(variant),
        duration: duration,
      );
    } else {
      TcSnackbar.show(
        context,
        message: message,
        variant: _toTcVariant(variant),
      );
    }
  }

  static TcSnackbarVariant _toTcVariant(AppSnackbarVariant v) {
    switch (v) {
      case AppSnackbarVariant.info:
        return TcSnackbarVariant.info;
      case AppSnackbarVariant.success:
        return TcSnackbarVariant.success;
      case AppSnackbarVariant.warning:
        return TcSnackbarVariant.warning;
      case AppSnackbarVariant.error:
        return TcSnackbarVariant.error;
    }
  }
}
