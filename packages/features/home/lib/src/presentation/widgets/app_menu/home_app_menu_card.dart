import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:home/src/presentation/widgets/app_menu/home_app_menu_item.dart';
import 'package:home/src/presentation/widgets/app_menu/notched_card_clipper.dart';

/// App menu card with a top-left notched cutout and an overlapping icon badge.
class HomeAppMenuCard extends StatelessWidget {
  const HomeAppMenuCard({
    super.key,
    required this.app,
    required this.isListMode,
    required this.onTap,
  });

  final HomeAppMenuItem app;
  final bool isListMode;
  final VoidCallback onTap;

  static const double _iconSize = 46;
  static const double _cardInset = 10;
  static const double _notchGap = 5;
  static const double _iconRadius = 12;
  static const double _cardRadius = 10;
  static const double _filletRadius = 10;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: _cardInset, left: _cardInset),
          child: SizedBox(
            width: double.infinity,
            child: ClipPath(
              clipper: const NotchedCardClipper(
                notchWidth: (_iconSize - _cardInset) + _notchGap,
                notchHeight: (_iconSize - _cardInset) + _notchGap,
                notchInnerRadius: _iconRadius + _notchGap,
                notchFilletRadius: _filletRadius,
                cardRadius: _cardRadius,
              ),
              child: Material(
                color: app.color,
                child: InkWell(
                  onTap: onTap,
                  splashColor: Colors.white.withValues(alpha: 0.16),
                  highlightColor: Colors.white.withValues(alpha: 0.08),
                  child: isListMode
                      ? _ListCardContent(app: app, textTheme: textTheme)
                      : _GridCardContent(app: app, textTheme: textTheme),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          child: IgnorePointer(
            child: Container(
              width: _iconSize,
              height: _iconSize,
              decoration: BoxDecoration(
                color: _softTint(app.color),
                borderRadius: BorderRadius.circular(_iconRadius),
              ),
              alignment: Alignment.center,
              child: SolarIcon(
                app.icon,
                size: 21,
                color: app.color,
                style: SolarIconStyle.boldDuotone,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Color _softTint(Color color) {
    return Color.lerp(color, Colors.white, 0.82) ?? Colors.white;
  }
}

class _GridCardContent extends StatelessWidget {
  const _GridCardContent({
    required this.app,
    required this.textTheme,
  });

  final HomeAppMenuItem app;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 48, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            app.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.titleSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (app.subtitle.trim().isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(
              app.subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodySmall?.copyWith(
                color: Colors.white.withValues(alpha: 0.85),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ListCardContent extends StatelessWidget {
  const _ListCardContent({
    required this.app,
    required this.textTheme,
  });

  final HomeAppMenuItem app;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(50, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            app.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.titleSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (app.description.trim().isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              app.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodySmall?.copyWith(
                color: Colors.white.withValues(alpha: 0.85),
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
