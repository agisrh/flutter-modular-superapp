import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:home/src/l10n/home_l10n_extension.dart';
import 'package:home/src/presentation/widgets/app_menu/home_app_menu_card.dart';
import 'package:home/src/presentation/widgets/app_menu/home_app_menu_item.dart';
import 'package:home/src/presentation/widgets/app_menu/home_app_menu_view_switch.dart';

export 'package:home/src/presentation/widgets/app_menu/home_app_menu_item.dart';

/// Adaptive Home menu section that defaults to a 2-column grid (> 2 apps)
/// or a vertical descriptive list (<= 2 apps) and lets the user toggle views.
class HomeAppMenuSection extends StatefulWidget {
  const HomeAppMenuSection({
    super.key,
    required this.apps,
    this.onAppTap,
    this.emptyActionLabel,
    this.onEmptyAction,
  });

  final List<HomeAppMenuItem> apps;
  final ValueChanged<HomeAppMenuItem>? onAppTap;
  final String? emptyActionLabel;
  final VoidCallback? onEmptyAction;

  @override
  State<HomeAppMenuSection> createState() => _HomeAppMenuSectionState();
}

class _HomeAppMenuSectionState extends State<HomeAppMenuSection> {
  late bool _isGridMode;

  @override
  void initState() {
    super.initState();
    _isGridMode = widget.apps.length > 2;
  }

  @override
  void didUpdateWidget(covariant HomeAppMenuSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.apps.length != widget.apps.length) {
      _isGridMode = widget.apps.length > 2;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.apps.isEmpty) {
      return AppEmptyState(
        compact: true,
        variant: AppEmptyStateVariant.noModule,
        title: context.l10n.homeAppMenuEmptyTitle,
        description: context.l10n.homeAppMenuEmptySubtitle,
        actionLabel: widget.emptyActionLabel,
        onAction: widget.onEmptyAction,
      );
    }

    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(
          textTheme: textTheme,
          isGridMode: _isGridMode,
          onViewModeChanged: (isGrid) {
            if (_isGridMode == isGrid) return;
            setState(() => _isGridMode = isGrid);
          },
        ),
        const SizedBox(height: 14),
        _AnimatedModeSwitch(
          isGridMode: _isGridMode,
          child: _isGridMode ? _buildGrid() : _buildList(),
        ),
      ],
    );
  }

  Widget _buildGrid() {
    final rows = <Widget>[];
    for (var i = 0; i < widget.apps.length; i += 2) {
      final first = widget.apps[i];
      final second = i + 1 < widget.apps.length ? widget.apps[i + 1] : null;

      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: HomeAppMenuCard(
                  app: first,
                  isListMode: false,
                  onTap: () => widget.onAppTap?.call(first),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: second != null
                    ? HomeAppMenuCard(
                        app: second,
                        isListMode: false,
                        onTap: () => widget.onAppTap?.call(second),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );

      if (i + 2 < widget.apps.length) {
        rows.add(const SizedBox(height: 14));
      }
    }

    return Column(children: rows);
  }

  Widget _buildList() {
    return Column(
      children: [
        for (var i = 0; i < widget.apps.length; i++) ...[
          HomeAppMenuCard(
            app: widget.apps[i],
            isListMode: true,
            onTap: () => widget.onAppTap?.call(widget.apps[i]),
          ),
          if (i + 1 < widget.apps.length) const SizedBox(height: 14),
        ],
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.textTheme,
    required this.isGridMode,
    required this.onViewModeChanged,
  });

  final TextTheme textTheme;
  final bool isGridMode;
  final ValueChanged<bool> onViewModeChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.homeAppMenuTitle,
                  style: textTheme.titleSmall?.copyWith(
                    color: AppColors.ink.c900,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.homeAppMenuSubtitle,
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.ink.c500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          HomeAppMenuViewSwitch(
            isGridMode: isGridMode,
            onChanged: onViewModeChanged,
          ),
        ],
      ),
    );
  }
}

/// Cross-fades and scales between the grid and list layouts.
class _AnimatedModeSwitch extends StatelessWidget {
  const _AnimatedModeSwitch({
    required this.isGridMode,
    required this.child,
  });

  final bool isGridMode;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 280),
        reverseDuration: const Duration(milliseconds: 200),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        layoutBuilder: (currentChild, previousChildren) {
          return Stack(
            alignment: Alignment.topCenter,
            clipBehavior: Clip.none,
            children: [
              for (final child in previousChildren)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: IgnorePointer(child: child),
                ),
              if (currentChild != null) currentChild,
            ],
          );
        },
        transitionBuilder: (child, animation) {
          final scale = Tween<double>(begin: 0.975, end: 1.0).animate(
            CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            ),
          );
          return FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: scale,
              alignment: Alignment.topCenter,
              child: child,
            ),
          );
        },
        child: KeyedSubtree(
          key: ValueKey(isGridMode),
          child: child,
        ),
      ),
    );
  }
}
