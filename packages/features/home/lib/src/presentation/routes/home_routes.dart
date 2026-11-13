import 'package:core_config/core_config.dart';
import 'package:go_router/go_router.dart';
import 'package:home/src/presentation/pages/home_page.dart';

/// Route definitions for the Home module.
class HomeRoutes {
  static const String home = AppRoutes.home;

  static List<GoRoute> get routes => [
        GoRoute(
          path: home,
          builder: (context, state) => const HomePage(),
        ),
      ];
}

