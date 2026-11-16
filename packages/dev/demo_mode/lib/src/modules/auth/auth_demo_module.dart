import 'package:auth/auth.dart';
import 'package:demo_mode/src/core/demo_json_loader.dart';
import 'package:demo_mode/src/core/demo_module.dart';
import 'package:demo_mode/src/core/demo_session_state.dart';
import 'package:demo_mode/src/core/mock_api_registry.dart';
import 'package:demo_mode/src/demo_data.dart';
import 'package:demo_mode/src/modules/auth/auth_form_seed.dart';
import 'package:demo_mode/src/modules/auth/auth_json_fixtures.dart';
import 'package:demo_mode/src/modules/auth/auth_mock_handlers.dart';
import 'package:get_it/get_it.dart';

class AuthDemoModule extends DemoModule {
  const AuthDemoModule();

  @override
  String get name => 'auth';

  @override
  Map<String, String> get fixtures => authJsonFixtures;

  @override
  List<MockApiRoute> routes(DemoSessionState session, DemoJsonLoader loader) =>
      AuthMockHandlers(session, loader).routes;

  @override
  void seed(GetIt getIt) {
    final config = getIt<AuthConfig>();
    config.demoCredentials = AuthDemoCredentials(
      identifier: AuthFormSeed.primaryIdentifier(
        email: config.identifier == LoginIdentifier.email,
      ),
      password: DemoData.password,
    );
  }
}
