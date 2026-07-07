import 'package:go_router/go_router.dart';
import 'package:ess/src/presentation/pages/ess_page.dart';

class EssRoutes {
  static const String ess = '/ess';

  static List<GoRoute> get routes => [
        GoRoute(
          path: ess,
          builder: (context, state) => const EssPage(),
        ),
      ];
}
