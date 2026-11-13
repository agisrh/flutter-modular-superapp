import 'package:demo_mode/src/core/demo_json_loader.dart';
import 'package:demo_mode/src/core/demo_module.dart';
import 'package:demo_mode/src/core/demo_session_state.dart';
import 'package:demo_mode/src/core/mock_api_registry.dart';
import 'package:demo_mode/src/modules/home/home_json_fixtures.dart';
import 'package:demo_mode/src/modules/home/home_mock_handlers.dart';

class HomeDemoModule extends DemoModule {
  const HomeDemoModule();

  @override
  String get name => 'home';

  @override
  Map<String, String> get fixtures => homeJsonFixtures;

  @override
  List<MockApiRoute> routes(DemoSessionState session, DemoJsonLoader loader) =>
      HomeMockHandlers(session, loader).routes;
}
