import 'package:auth/auth.dart';
import 'package:get_it/get_it.dart';
import 'package:kalogkit/kalogkit.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:home/src/l10n/home_l10n_extension.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.homeL10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.homeTitle),
        backgroundColor: KalogkitColors.primaryMain,
        foregroundColor: KalogkitColors.white,
        actions: [
          IconButton(
            icon: const Icon(SolarLinearIcons.logout),
            onPressed: () async {
              // Handle Logout logic
              await GetIt.I<AuthRepository>().logout();
              if (context.mounted) {
                context.go('/login');
              }
            },
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              SolarLinearIcons.widget,
              size: 64,
              color: KalogkitColors.primaryMain,
            ),
            const SizedBox(height: 24),
            Text(
              l10n.homeTitle,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 5),
            Text(
              l10n.homeWelcome,
              style: const TextStyle(color: KalogkitColors.grey600),
            ),
            const SizedBox(height: 32),
            KalogkitButton(
              label: 'Buka Revenue',
              onPressed: () => context.go('/dashboard'),
            ),
            const SizedBox(height: 16),
            KalogkitButton(
              label: 'Buka ESS',
              variant: KalogkitButtonVariant.outlined,
              onPressed: () => context.go('/ess'),
            ),
          ],
        ),
      ),
    );
  }
}
