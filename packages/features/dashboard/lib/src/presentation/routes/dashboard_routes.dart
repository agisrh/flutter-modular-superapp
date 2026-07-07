import 'package:go_router/go_router.dart';
import 'package:dashboard/src/presentation/pages/dashboard_page.dart';

class DashboardRoutes {
  static const String dashboard = '/dashboard';

  static List<GoRoute> get routes => [
        GoRoute(
          path: dashboard,
          builder: (context, state) => const DashboardPage(),
        ),
      ];
}
