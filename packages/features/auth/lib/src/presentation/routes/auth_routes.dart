import 'package:go_router/go_router.dart';
import 'package:auth/src/presentation/pages/login_page.dart';
import 'package:auth/src/presentation/pages/onboarding_page.dart';

class AuthRoutes {
  static const String login = '/login';
  static const String onboarding = '/onboarding';

  static List<GoRoute> get routes => [
        GoRoute(
          path: login,
          builder: (context, state) => const LoginPage(),
        ),
        GoRoute(
          path: onboarding,
          builder: (context, state) => const OnboardingPage(),
        ),
      ];
}
