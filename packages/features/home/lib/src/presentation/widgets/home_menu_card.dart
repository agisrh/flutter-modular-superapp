import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:home/src/presentation/widgets/home_menu_item.dart';

/// One feature tile: a tinted icon, the title and an optional subtitle.
class HomeMenuCard extends StatelessWidget {
  const HomeMenuCard({super.key, required this.item, required this.onTap});

  final HomeMenuItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final subtitle = item.subtitle.trim();

    return Material(
      color: AppColors.surface.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: item.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: SolarIcon(
                  item.icon,
                  size: 22,
                  color: item.color,
                  style: SolarIconStyle.boldDuotone,
                ),
              ),
              const Spacer(),
              Text(
                item.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleSmall?.copyWith(
                  color: AppColors.ink.c900,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (subtitle.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.ink.c500,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
