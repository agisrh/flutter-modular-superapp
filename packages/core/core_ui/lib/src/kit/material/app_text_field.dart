import 'package:flutter/material.dart';
import '../../colors/app_colors.dart';
import '../app_text_field_variant.dart';

/// Text field component implemented using pure Flutter Material widgets.
class AppTextField extends StatefulWidget {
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
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  TextEditingController? _internalController;

  TextEditingController get _effectiveController =>
      widget.controller ??
      (_internalController ??=
          TextEditingController(text: widget.initialValue));

  @override
  void didUpdateWidget(AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller == null && oldWidget.controller != null) {
      _internalController = TextEditingController(text: widget.initialValue);
    } else if (widget.controller != null && oldWidget.controller == null) {
      _internalController?.dispose();
      _internalController = null;
    }
  }

  @override
  void dispose() {
    _internalController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final effectiveRadius = BorderRadius.circular(widget.borderRadius ?? 10);
    final isFilled = widget.variant == AppTextFieldVariant.filled;

    final border = isFilled
        ? OutlineInputBorder(
            borderRadius: effectiveRadius,
            borderSide: BorderSide.none,
          )
        : OutlineInputBorder(
            borderRadius: effectiveRadius,
            borderSide: BorderSide(color: AppColors.line.control),
          );

    final focusedBorder = OutlineInputBorder(
      borderRadius: effectiveRadius,
      borderSide: BorderSide(color: AppColors.brand.blue, width: 1.5),
    );

    return TextField(
      controller: _effectiveController,
      obscureText: widget.obscureText,
      onChanged: widget.onChanged,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      enabled: widget.enabled,
      decoration: InputDecoration(
        hintText: widget.placeholder,
        hintStyle: TextStyle(color: AppColors.ink.c400, fontSize: 14),
        errorText: widget.errorText,
        prefixIcon: widget.prefixIcon,
        suffixIcon: widget.suffixIcon,
        filled: isFilled,
        fillColor: isFilled ? AppColors.surface.field : Colors.transparent,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: border,
        enabledBorder: border,
        focusedBorder: focusedBorder,
      ),
    );
  }
}
