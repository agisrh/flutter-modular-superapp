import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:home/src/l10n/home_l10n_extension.dart';

/// Top navigation bar for the Home page.
class HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  const HomeAppBar({
    super.key,
    this.unreadNotificationCount = 0,
    this.onNotificationTap,
  });

  final int unreadNotificationCount;
  final VoidCallback? onNotificationTap;

  static const double _bottomHeight = 12;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + _bottomHeight);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: AppColors.surface.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleSpacing: 20,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'John Doe',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.titleSmall?.copyWith(
              color: AppColors.ink.c900,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            'Admin Ops Muaralawai',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall?.copyWith(
              color: AppColors.ink.c500,
            ),
          ),
        ],
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 20),
          child: Center(
            child: _NotificationButton(
              unreadCount: unreadNotificationCount,
              onTap: onNotificationTap,
            ),
          ),
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(_bottomHeight),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Divider(
            height: 1,
            thickness: 0.8,
            color: AppColors.line.soft,
          ),
        ),
      ),
    );
  }
}

class _NotificationButton extends StatelessWidget {
  const _NotificationButton({
    required this.unreadCount,
    this.onTap,
  });

  final int unreadCount;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: context.l10n.homeNotificationsLabel,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
            color: AppColors.brand.blueTint,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              splashColor: AppColors.brand.blue.withValues(alpha: 0.14),
              highlightColor: AppColors.brand.blue.withValues(alpha: 0.08),
              child: SizedBox(
                width: 42,
                height: 42,
                child: Center(
                  child: SolarIcon(
                    SolarIcons.bell,
                    size: 20,
                    color: AppColors.brand.blue,
                    style: SolarIconStyle.bold,
                  ),
                ),
              ),
            ),
          ),
          if (unreadCount > 0)
            Positioned(
              top: 2,
              right: 2,
              child: IgnorePointer(
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: AppColors.red.main,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.surface.white,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
