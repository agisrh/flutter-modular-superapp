import 'package:auth/auth.dart';
import 'package:home/home.dart';
import 'package:go_router/go_router.dart';
import 'package:superapp/di/injection.dart';
import 'package:core_storage/core_storage.dart';

class AppRouter {
  static final AppStorage _storage = serviceLocator<AppStorage>();

  static final GoRouter router = GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final bool loggedIn = _storage.accessToken.isNotEmpty;
      final bool loggingIn = state.matchedLocation == AuthRoutes.login;

      // If not logged in and not on login page, redirect to login
      if (!loggedIn && !loggingIn) {
        return AuthRoutes.login;
      }

      // If logged in and on login page, redirect to home
      if (loggedIn && loggingIn) {
        return HomeRoutes.home;
      }

      // If on root, decide based on login status
      if (state.matchedLocation == '/') {
        return loggedIn ? HomeRoutes.home : AuthRoutes.login;
      }

      return null;
    },
    routes: [
      ...AuthRoutes.routes,
      ...HomeRoutes.routes,
    ],
  );
}
