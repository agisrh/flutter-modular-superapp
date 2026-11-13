import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';

/// Single device capability row with a circular tinted icon badge and
/// light-title / bold-value status label.
class DeviceStatusIndicator extends StatelessWidget {
  const DeviceStatusIndicator({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.isActive,
    required this.activeTintColor,
    required this.activeIconColor,
  });

  final String icon;
  final String title;
  final String value;
  final bool isActive;
  final Color activeTintColor;
  final Color activeIconColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final badgeColor = isActive ? activeTintColor : AppColors.surface.field;
    final iconColor = isActive ? activeIconColor : AppColors.ink.c500;
    final valueColor = isActive ? AppColors.ink.c900 : AppColors.ink.c500;

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: badgeColor,
          ),
          child: SolarIcon(
            icon,
            color: iconColor,
            style: SolarIconStyle.bold,
            size: 12,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text.rich(
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            TextSpan(
              children: [
                TextSpan(
                  text: '$title ',
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.ink.c500,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                TextSpan(
                  text: value,
                  style: textTheme.bodySmall?.copyWith(
                    color: valueColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

