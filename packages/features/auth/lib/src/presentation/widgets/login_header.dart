import 'package:flutter/material.dart';
import 'package:core_ui/core_ui.dart';
import 'package:auth/src/l10n/auth_l10n_extension.dart';

class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Placeholder artwork: replace it with your own illustration or logo.
        Container(
          width: double.infinity,
          height: 150,
          decoration: BoxDecoration(
            color: AppColors.brand.blueTint,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Center(
            child: SolarIcon(
              SolarIcons.lockPassword,
              size: 64,
              color: AppColors.brand.blue,
              style: SolarIconStyle.boldDuotone,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            context.l10n.loginTitle,
            textAlign: TextAlign.start,
            style: textTheme.headlineSmall?.copyWith(
              color: AppColors.ink.c900,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            context.l10n.loginSubtitle,
            textAlign: TextAlign.start,
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.ink.c500,
            ),
          ),
        ),
      ],
    );
  }
}
