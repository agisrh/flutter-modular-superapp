import 'package:go_router/go_router.dart';
import 'package:superapp/di/injection.dart';
import 'package:core_config/core_config.dart';
import 'package:core_storage/core_storage.dart';
import 'package:tecta_inspector/tecta_inspector.dart';

class AppRouter {
  static GoRouter buildRouter(List<FeatureModule> modules) {
    serviceLocator<AppStorage>();

    return GoRouter(
      navigatorKey: TcInspector.navigatorKey,
      observers: [TcInspectorNavigatorObserver()],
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

          // Logged-in landing is fixed so adding or reordering modules never changes it.
          final firstAuthRoute = modules
              .expand((m) => m.routes)
              .whereType<GoRoute>()
              .firstOrNull;
          return loggedIn ? AppRoutes.home : firstAuthRoute?.path;
        }

        return null;
      },
      routes: modules.expand((m) => m.routes).toList(),
    );
  }
}
