import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// [AppTextField] is a highly customizable text input system.
class AppTextField extends StatefulWidget {
  final String label;
  final String? placeholder;
  final String? initialValue;
  final TextEditingController? controller;
  final bool isPassword;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final TextInputType keyboardType;
  final Color? borderColor;
  final Color? focusedBorderColor;
  final double borderRadius;
  final bool isEnabled;
  final EdgeInsetsGeometry? contentPadding;
  final TextStyle? textStyle;
  final TextStyle? hintStyle;
  final TextStyle? labelStyle;

  const AppTextField({
    super.key,
    required this.label,
    this.placeholder,
    this.initialValue,
    this.controller,
    this.isPassword = false,
    this.prefixIcon,
    this.suffixIcon,
    this.errorText,
    this.onChanged,
    this.keyboardType = TextInputType.text,
    this.borderColor,
    this.focusedBorderColor,
    this.borderRadius = 8.0,
    this.isEnabled = true,
    this.contentPadding,
    this.textStyle,
    this.hintStyle,
    this.labelStyle,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _obscureText;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.isPassword;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: widget.labelStyle ??
              TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.grey300 : AppColors.grey800,
              ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          initialValue: widget.initialValue,
          controller: widget.controller,
          obscureText: _obscureText,
          onChanged: widget.onChanged,
          keyboardType: widget.keyboardType,
          enabled: widget.isEnabled,
          style: widget.textStyle ??
              TextStyle(
                fontSize: 14,
                color: isDark ? AppColors.white : AppColors.grey800,
              ),
          decoration: InputDecoration(
            hintText: widget.placeholder,
            hintStyle: widget.hintStyle ?? const TextStyle(color: AppColors.grey400),
            prefixIcon: widget.prefixIcon != null
                ? IconTheme(
                    data: IconThemeData(
                      color: isDark ? AppColors.grey400 : AppColors.grey600,
                    ),
                    child: widget.prefixIcon!,
                  )
                : null,
            suffixIcon: widget.isPassword
                ? IconButton(
                    icon: Icon(
                      _obscureText ? LucideIcons.eye : LucideIcons.eyeOff,
                      size: 20,
                      color: isDark ? AppColors.grey400 : AppColors.grey600,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscureText = !_obscureText;
                      });
                    },
                  )
                : widget.suffixIcon,
            errorText: widget.errorText,
            contentPadding: widget.contentPadding ??
                const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
            filled: true,
            fillColor: widget.isEnabled
                ? (isDark ? AppColors.darkSurface : AppColors.white)
                : (isDark ? AppColors.darkBorder : AppColors.grey100),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              borderSide: BorderSide(
                color: widget.borderColor ?? (isDark ? AppColors.darkBorder : AppColors.grey300),
                width: 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              borderSide: BorderSide(
                color: widget.focusedBorderColor ?? theme.colorScheme.primary,
                width: 1,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              borderSide: const BorderSide(
                color: AppColors.error,
                width: 1,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              borderSide: const BorderSide(
                color: AppColors.error,
                width: 1,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
