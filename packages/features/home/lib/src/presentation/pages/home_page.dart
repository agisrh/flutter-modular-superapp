import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:home/src/l10n/home_l10n_extension.dart';
import 'package:home/src/presentation/bloc/home_menu/home_menu_bloc.dart';
import 'package:home/src/presentation/widgets/home_app_bar.dart';
import 'package:home/src/presentation/widgets/home_menu_content.dart';
import 'package:home/src/presentation/widgets/home_bottom_bar.dart';
import 'package:home/src/presentation/widgets/home_device_health_card.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<HomeMenuBloc>(
      create: (_) => GetIt.I<HomeMenuBloc>()..add(const HomeMenuRequested()),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatefulWidget {
  const _HomeView();

  @override
  State<_HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<_HomeView> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final activeIndex = _currentIndex.clamp(0, 2);

    return Scaffold(
      backgroundColor: AppColors.surface.canvas,
      appBar: HomeAppBar(
        onNotificationTap: () => AppSnackbar.show(
          context,
          variant: AppSnackbarVariant.info,
          message: l10n.homeOpenNotificationsMessage,
        ),
      ),
      body: IndexedStack(
        index: activeIndex,
        children: [
          const _OverviewTab(),
          AppEmptyState(
            variant: AppEmptyStateVariant.maintenance,
            title: l10n.homeTabActivity,
            description: l10n.homeFeatureComingSoonDescription,
          ),
          AppEmptyState(
            variant: AppEmptyStateVariant.maintenance,
            title: l10n.homeTabAccount,
            description: l10n.homeFeatureComingSoonDescription,
          ),
        ],
      ),
      bottomNavigationBar: HomeBottomBar(
        currentIndex: activeIndex,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }
}

/// First tab: the device health card above the app menu.
class _OverviewTab extends StatelessWidget {
  const _OverviewTab();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HomeDeviceHealthCard(
            isGpsEnabled: false,
            onTap: () => AppSnackbar.show(
              context,
              variant: AppSnackbarVariant.success,
              message: context.l10n.homeDeviceReadyMessage,
            ),
          ),
          const SizedBox(height: 24),
          const HomeMenuContent(),
        ],
      ),
    );
  }
}
