import 'package:go_router/go_router.dart';
import 'package:auth/src/presentation/pages/login_page.dart';

class AuthRoutes {
  static const String login = '/login';

  static List<GoRoute> get routes => [
        GoRoute(
          path: login,
          builder: (context, state) => const LoginPage(),
        ),
      ];
}
