import 'package:kalogkit/kalogkit.dart';
import 'package:flutter/material.dart';

import 'onboarding_illustration_frame.dart';

class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const LoginIllustration(),
        const SizedBox(height: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              "Hai Kalogers,",
              style: KalogkitTypography.h3.copyWith(
                color: KalogkitColors.grey900,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Silahkan masuk untuk mulai mengelola seluruh aktivitas kerja Anda hari ini.",
              style: KalogkitTypography.body2.copyWith(
                color: KalogkitColors.grey600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ],
    );
  }
}
