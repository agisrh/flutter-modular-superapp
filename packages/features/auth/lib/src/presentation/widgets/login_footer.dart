import 'package:flutter/material.dart';
import 'package:core_ui/core_ui.dart';

/// Displays the application title, version, and build number at the bottom of the login screen.
class LoginFooter extends StatelessWidget {
  const LoginFooter({
    super.key,
    this.appName = 'Super App',
    this.version = '1.0.0',
    this.buildNumber = '12',
  });

  final String appName;
  final String version;
  final String buildNumber;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 4,
        children: [
          Text(
            appName,
            style: textTheme.bodySmall?.copyWith(
              color: AppColors.ink.c500,
              fontWeight: FontWeight.w600,
            ),
          ),
          Container(
            width: 3.5,
            height: 3.5,
            decoration: BoxDecoration(
              color: AppColors.ink.c400,
              shape: BoxShape.circle,
            ),
          ),
          Text(
            '$version ($buildNumber)',
            style: textTheme.bodySmall?.copyWith(
              color: AppColors.ink.c400,
              fontWeight: FontWeight.w500,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
