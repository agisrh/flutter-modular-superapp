import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:home/src/l10n/home_l10n_extension.dart';

class _BottomNavItem {
  const _BottomNavItem({
    required this.label,
    required this.icon,
  });

  final String label;
  final String icon;
}

/// Bottom navigation bar for the Home shell.
class HomeBottomBar extends StatelessWidget {
  const HomeBottomBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = [
      _BottomNavItem(label: l10n.homeTitle, icon: SolarIcons.home2),
      _BottomNavItem(label: l10n.homeTabActivity, icon: SolarIcons.layoutList),
      _BottomNavItem(label: l10n.homeTabAccount, icon: SolarIcons.userCircle),
    ];

    return Material(
      color: AppColors.surface.white,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: AppColors.line.soft,
              width: 0.5,
            ),
          ),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 64,
            width: double.infinity,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 300),
                  child: Row(
                    children: [
                      for (var index = 0; index < items.length; index++)
                        Expanded(
                          child: _BottomNavTile(
                            item: items[index],
                            selected: index == currentIndex,
                            onTap: () => onTap(index),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomNavTile extends StatelessWidget {
  const _BottomNavTile({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final _BottomNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final color = selected ? AppColors.brand.blue : AppColors.ink.c400;

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SolarIcon(
            item.icon,
            size: 22,
            color: color,
            style: selected ? SolarIconStyle.bold : SolarIconStyle.linear,
          ),
          const SizedBox(height: 4),
          Text(
            item.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelSmall?.copyWith(
              color: color,
              letterSpacing: 0.6,
              fontWeight: selected ? FontWeight.w500 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
