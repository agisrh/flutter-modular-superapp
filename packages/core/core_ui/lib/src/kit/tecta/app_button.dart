import 'package:flutter/material.dart';
import 'package:tecta_ui/tecta_ui.dart';

import '../app_button_variant.dart';

/// Button component backed by [TcButton].
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.contained,
    this.size = AppButtonSize.medium,
    this.loading = false,
    this.icon,
    this.fullWidth = false,
    this.height,
    this.borderRadius,
    this.elevation = 0,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final bool loading;
  final Widget? icon;
  final bool fullWidth;
  final double? height;
  final BorderRadius? borderRadius;
  final double? elevation;

  @override
  Widget build(BuildContext context) {
    return TcButton(
      label: label,
      onPressed: onPressed,
      variant: _toTcVariant(variant),
      size: _toTcSize(size),
      loading: loading,
      icon: icon,
      fullWidth: fullWidth,
      height: height,
      borderRadius: borderRadius,
      elevation: elevation,
    );
  }

  static TcButtonVariant _toTcVariant(AppButtonVariant v) {
    switch (v) {
      case AppButtonVariant.contained:
        return TcButtonVariant.contained;
      case AppButtonVariant.outlined:
        return TcButtonVariant.outlined;
      case AppButtonVariant.text:
        return TcButtonVariant.text;
    }
  }

  static TcButtonSize _toTcSize(AppButtonSize s) {
    switch (s) {
      case AppButtonSize.small:
        return TcButtonSize.small;
      case AppButtonSize.medium:
        return TcButtonSize.medium;
    }
  }
}
