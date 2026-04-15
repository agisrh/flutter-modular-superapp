import 'package:go_router/go_router.dart';
import 'package:home/src/presentation/pages/home_page.dart';

class HomeRoutes {
  static const String home = '/home';

  static List<GoRoute> get routes => [
        GoRoute(
          path: home,
          builder: (context, state) => const HomePage(),
        ),
      ];
}
