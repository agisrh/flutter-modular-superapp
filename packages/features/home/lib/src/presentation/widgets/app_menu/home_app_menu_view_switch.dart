import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:home/src/l10n/home_l10n_extension.dart';

/// Pill-shaped segmented switch for toggling between grid and list layouts.
class HomeAppMenuViewSwitch extends StatelessWidget {
  const HomeAppMenuViewSwitch({
    super.key,
    required this.isGridMode,
    required this.onChanged,
  });

  final bool isGridMode;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Container(
      width: 76,
      height: 36,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.surface.field,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.line.soft),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            alignment:
                isGridMode ? Alignment.centerLeft : Alignment.centerRight,
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            child: Container(
              width: 34,
              height: 28,
              decoration: BoxDecoration(
                color: AppColors.surface.white,
                borderRadius: BorderRadius.circular(999),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
            ),
          ),
          Row(
            children: [
              _SwitchOption(
                icon: SolarIcons.widget2,
                label: l10n.homeViewGridLabel,
                selected: isGridMode,
                onTap: () => onChanged(true),
              ),
              _SwitchOption(
                icon: SolarIcons.list,
                label: l10n.homeViewListLabel,
                selected: !isGridMode,
                onTap: () => onChanged(false),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SwitchOption extends StatelessWidget {
  const _SwitchOption({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Center(
            child: TweenAnimationBuilder<Color?>(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              tween: ColorTween(
                end: selected ? AppColors.brand.blue : AppColors.ink.c400,
              ),
              builder: (context, color, _) {
                return SolarIcon(
                  icon,
                  size: 16,
                  color: color,
                  style: SolarIconStyle.bold,
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
