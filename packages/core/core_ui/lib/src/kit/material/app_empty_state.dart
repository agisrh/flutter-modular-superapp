import 'package:flutter/material.dart';
import '../../assets/app_images.dart';
import '../../colors/app_colors.dart';
import '../app_button_variant.dart';
import '../app_empty_state_variant.dart';
import 'app_button.dart';

/// Shared empty, error, offline, search, permission, and maintenance state
/// component implemented using pure Flutter Material widgets.
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.title,
    this.description,
    this.variant = AppEmptyStateVariant.empty,
    this.illustration,
    this.illustrationHeight,
    this.action,
    this.actionLabel,
    this.onAction,
    this.actionVariant = AppButtonVariant.contained,
    this.actionIcon,
    this.actionLoading = false,
    this.compact = false,
    this.decoration,
    this.padding,
  });

  /// Main heading displayed below the illustration.
  final String title;

  /// Optional supporting explanation displayed below [title].
  final String? description;

  /// Preset state variant controlling the default SVG illustration.
  final AppEmptyStateVariant variant;

  /// Optional custom widget overriding the default [variant] SVG illustration.
  final Widget? illustration;

  /// Overrides the SVG height. Defaults to `112` when [compact] or `152` otherwise.
  final double? illustrationHeight;

  /// Optional fully custom action widget rendered below [description].
  ///
  /// When provided, takes precedence over [actionLabel] and [onAction].
  final Widget? action;

  /// Label for the default [AppButton] CTA rendered when [action] is `null`.
  final String? actionLabel;

  /// Tap callback for the default [AppButton] CTA.
  final VoidCallback? onAction;

  /// Visual variant for the default [AppButton] CTA.
  final AppButtonVariant actionVariant;

  /// Optional leading icon inside the default [AppButton] CTA.
  final Widget? actionIcon;

  /// Whether the default [AppButton] CTA displays a loading indicator.
  final bool actionLoading;

  /// Uses tighter spacing and smaller typography/illustration suitable for inline sections.
  final bool compact;

  /// Optional container decoration when custom framing is explicitly desired.
  final BoxDecoration? decoration;

  /// Optional inner padding overriding defaults.
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final resolvedTitleStyle =
        (compact ? textTheme.titleSmall : textTheme.titleMedium)?.copyWith(
      color: AppColors.ink.c900,
      fontWeight: FontWeight.w700,
    );
    final resolvedDescriptionStyle = textTheme.bodySmall?.copyWith(
      color: AppColors.ink.c500,
      height: 1.45,
    );

    final resolvedIllustration = illustration ??
        AppImages.emptyState(
          variant.assetPath,
          height: illustrationHeight ?? (compact ? 112 : 152),
        );

    final actionWidget = _buildAction();

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        resolvedIllustration,
        SizedBox(height: compact ? 10 : 14),
        Text(
          title,
          style: resolvedTitleStyle,
          textAlign: TextAlign.center,
        ),
        if (description != null && description!.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            description!,
            style: resolvedDescriptionStyle,
            textAlign: TextAlign.center,
          ),
        ],
        if (actionWidget != null) ...[
          SizedBox(height: compact ? 12 : 16),
          actionWidget,
        ],
      ],
    );

    return Container(
      decoration: decoration,
      padding: padding ??
          (compact
              ? const EdgeInsets.symmetric(horizontal: 16, vertical: 20)
              : const EdgeInsets.symmetric(horizontal: 24, vertical: 32)),
      child: Center(child: content),
    );
  }

  Widget? _buildAction() {
    if (action != null) return action;
    if (actionLabel == null) return null;

    return AppButton(
      label: actionLabel!,
      variant: actionVariant,
      size: compact ? AppButtonSize.small : AppButtonSize.medium,
      borderRadius: const BorderRadius.all(Radius.circular(10)),
      elevation: 0,
      icon: actionIcon,
      loading: actionLoading,
      onPressed: onAction,
    );
  }
}
