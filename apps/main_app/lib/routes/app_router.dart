import 'package:go_router/go_router.dart';
import 'package:superapp/di/injection.dart';
import 'package:core_config/core_config.dart';
import 'package:core_storage/core_storage.dart';

class AppRouter {
  static GoRouter buildRouter(List<FeatureModule> modules) {
    serviceLocator<AppStorage>();

    return GoRouter(
      initialLocation: '/',
      redirect: (context, state) {
        // Each module handles its own redirect logic
        for (final module in modules) {
          final redirect = module.redirect(context, state);
          if (redirect != null) return redirect;
        }

        // If on root, let the first available module decide default landing
        if (state.matchedLocation == '/') {
          final AppStorage storage = serviceLocator<AppStorage>();
          final bool loggedIn = storage.accessToken.isNotEmpty;

          // Find the first route from each module as the "home" destination
          final firstAuthRoute = modules.expand((m) => m.routes).whereType<GoRoute>().firstOrNull;
          return loggedIn
              ? modules.last.routes.whereType<GoRoute>().firstOrNull?.path
              : firstAuthRoute?.path;
        }

        return null;
      },
      routes: modules.expand((m) => m.routes).toList(),
    );
  }
}
