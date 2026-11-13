import 'package:flutter/material.dart';
import '../../colors/app_colors.dart';
import '../app_button_variant.dart';

/// Button component implemented using pure Flutter Material widgets.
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
    final effectiveHeight =
        height ?? (size == AppButtonSize.small ? 36.0 : 48.0);
    final button = _button(
      onPressed: loading ? null : onPressed,
      radius: borderRadius ?? BorderRadius.circular(10),
      child: _content(),
    );

    if (fullWidth) {
      return SizedBox(
        width: double.infinity,
        height: effectiveHeight,
        child: button,
      );
    }
    if (height != null) {
      return SizedBox(height: effectiveHeight, child: button);
    }
    return button;
  }

  EdgeInsets get _padding => EdgeInsets.symmetric(
        horizontal: size == AppButtonSize.small ? 12 : 16,
        vertical: size == AppButtonSize.small ? 6 : 10,
      );

  Widget _content() {
    if (loading) {
      return SizedBox(
        width: 18,
        height: 18,
        child: CircularProgressIndicator(
          strokeWidth: 2.2,
          valueColor: AlwaysStoppedAnimation<Color>(
            variant == AppButtonVariant.contained
                ? Colors.white
                : AppColors.brand.blue,
          ),
        ),
      );
    }
    if (icon == null) return Text(label);
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        icon!,
        const SizedBox(width: 8),
        Text(label),
      ],
    );
  }

  Widget _button({
    required VoidCallback? onPressed,
    required BorderRadius radius,
    required Widget child,
  }) {
    final shape = RoundedRectangleBorder(borderRadius: radius);
    switch (variant) {
      case AppButtonVariant.contained:
        return ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            elevation: elevation ?? 0,
            backgroundColor: AppColors.brand.blue,
            foregroundColor: Colors.white,
            disabledBackgroundColor: AppColors.line.control,
            disabledForegroundColor: AppColors.ink.c400,
            shape: shape,
            padding: _padding,
          ),
          child: child,
        );
      case AppButtonVariant.outlined:
        return OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.brand.blue,
            disabledForegroundColor: AppColors.ink.c400,
            side: BorderSide(
              color: onPressed != null
                  ? AppColors.brand.blue
                  : AppColors.line.control,
            ),
            shape: shape,
            padding: _padding,
          ),
          child: child,
        );
      case AppButtonVariant.text:
        return TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.brand.blue,
            disabledForegroundColor: AppColors.ink.c400,
            shape: shape,
            padding: _padding,
          ),
          child: child,
        );
    }
  }
}
