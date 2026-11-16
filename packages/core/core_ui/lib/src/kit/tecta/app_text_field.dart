import 'package:flutter/material.dart';
import 'package:tecta_ui/tecta_ui.dart';

import '../app_text_field_variant.dart';

/// Text field component backed by [TcTextField].
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    this.placeholder,
    this.initialValue,
    this.controller,
    this.obscureText = false,
    this.onChanged,
    this.prefixIcon,
    this.suffixIcon,
    this.keyboardType,
    this.textInputAction,
    this.errorText,
    this.enabled = true,
    this.variant = AppTextFieldVariant.outlined,
    this.borderRadius,
  });

  final String? placeholder;
  final String? initialValue;
  final TextEditingController? controller;
  final bool obscureText;
  final ValueChanged<String>? onChanged;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final String? errorText;
  final bool enabled;
  final AppTextFieldVariant variant;
  final double? borderRadius;

  @override
  Widget build(BuildContext context) {
    return TcTextField(
      placeholder: placeholder,
      initialValue: initialValue,
      controller: controller,
      obscureText: obscureText,
      onChanged: onChanged,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      errorText: errorText,
      enabled: enabled,
      variant: _toTcVariant(variant),
      borderRadiusOverride: borderRadius,
    );
  }

  static TcTextFieldVariant _toTcVariant(AppTextFieldVariant v) {
    switch (v) {
      case AppTextFieldVariant.filled:
        return TcTextFieldVariant.filled;
      case AppTextFieldVariant.outlined:
        return TcTextFieldVariant.outlined;
    }
  }
}
