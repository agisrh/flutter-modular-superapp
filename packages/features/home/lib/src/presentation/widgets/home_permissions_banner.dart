import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:home/src/l10n/home_l10n_extension.dart';
import 'package:home/src/presentation/bloc/home_menu/home_menu_bloc.dart';

/// Shown above the menu when only public modules could be listed because the
/// permissions request failed; offers a retry.
class HomePermissionsBanner extends StatelessWidget {
  const HomePermissionsBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.orange.tint,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.orange.main.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          SolarIcon(
            SolarIcons.infoCircle,
            size: 20,
            color: AppColors.orange.main,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              l10n.homePermissionsUnavailableBanner,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.ink.c900,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: () =>
                context.read<HomeMenuBloc>().add(const HomeMenuRequested()),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              l10n.homeRetryButton,
              style: TextStyle(
                color: AppColors.brand.blue,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
