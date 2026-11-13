import 'package:flutter/material.dart';
import 'package:core_ui/core_ui.dart';
import 'package:auth/src/l10n/auth_l10n_extension.dart';

class AuthPlaceholderPage extends StatelessWidget {
  final String title;

  const AuthPlaceholderPage({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SolarIcon(SolarIcons.lockPassword),
            const SizedBox(width: 8),
            Text(title),
          ],
        ),
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SolarIcon(SolarIcons.lockPassword, size: 64),
            const SizedBox(height: 16),
            AppEmptyState(
              illustration: const SizedBox.shrink(),
              title: title,
              description: context.l10n.placeholderDescription(title),
            ),
          ],
        ),
      ),
    );
  }
}
