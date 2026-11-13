import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:home/src/l10n/home_l10n_extension.dart';
import 'package:home/src/presentation/bloc/home_menu/home_menu_bloc.dart';
import 'package:home/src/presentation/widgets/home_app_menu_section.dart';
import 'package:home/src/presentation/widgets/home_permissions_banner.dart';

/// Loads and shows the app menu: a spinner while loading, an error or empty
/// state with a retry, and the menu cards once the modules are known.
class HomeMenuContent extends StatelessWidget {
  const HomeMenuContent({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeMenuBloc, HomeMenuState>(
      builder: (context, state) {
        if (state.status == HomeMenuStatus.initial ||
            state.status == HomeMenuStatus.loading) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (state.status == HomeMenuStatus.failure) {
          return _retryState(
            context,
            variant: AppEmptyStateVariant.error,
            title: context.l10n.homeMenuLoadFailedTitle,
            description: state.errorMessage,
          );
        }
        if (state.menus.isEmpty) {
          return _retryState(
            context,
            variant: AppEmptyStateVariant.noModule,
            title: context.l10n.homeAppMenuEmptyTitle,
            description: context.l10n.homeAppMenuEmptySubtitle,
          );
        }
        return _menu(context, state);
      },
    );
  }

  Widget _retryState(
    BuildContext context, {
    required AppEmptyStateVariant variant,
    required String title,
    required String? description,
  }) {
    return AppEmptyState(
      compact: true,
      variant: variant,
      title: title,
      description: description,
      actionLabel: context.l10n.homeRetryButton,
      onAction: () =>
          context.read<HomeMenuBloc>().add(const HomeMenuRequested()),
    );
  }

  Widget _menu(BuildContext context, HomeMenuState state) {
    final routeById = <String, String>{};
    final apps = <HomeAppMenuItem>[];
    for (final resolved in state.menus) {
      final entry = resolved.entry;
      routeById[entry.normalizedId] = entry.routePath;
      apps.add(
        HomeAppMenuItem(
          id: entry.normalizedId,
          title: entry.titleBuilder(context),
          subtitle: entry.subtitleBuilder(context),
          description: entry.descriptionBuilder(context),
          icon: entry.icon,
          color: entry.color,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (state.permissionsUnavailable) ...[
          const HomePermissionsBanner(),
          const SizedBox(height: 16),
        ],
        HomeAppMenuSection(
          apps: apps,
          onAppTap: (app) {
            final routePath = routeById[app.id];
            if (routePath != null && routePath.isNotEmpty) {
              context.push(routePath);
            }
          },
        ),
      ],
    );
  }
}
