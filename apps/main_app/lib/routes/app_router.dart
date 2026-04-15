import 'package:auth/auth.dart';
import 'package:home/home.dart';
import 'package:go_router/go_router.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AuthRoutes.login,
    routes: [
      ...AuthRoutes.routes,
      ...HomeRoutes.routes,
    ],
  );
}
