import 'package:demo_mode/src/core/demo_json_loader.dart';
import 'package:demo_mode/src/core/demo_session_state.dart';
import 'package:demo_mode/src/core/mock_api_registry.dart';
import 'package:get_it/get_it.dart';

/// Module permission entry exposed by a demo module for `GET api/v1/modules`.
class DemoModulePermission {
  const DemoModulePermission({
    required this.code,
    this.enabled = true,
    this.order,
  });

  final String code;
  final bool enabled;
  final int? order;
}

abstract class DemoModule {
  const DemoModule();

  /// Folder/prefix name, e.g. 'auth' (fixture keys start with '<name>/').
  String get name;

  /// Fixture key ('auth/login_200.json') -> raw JSON string.
  Map<String, String> get fixtures => const {};

  List<MockApiRoute> routes(DemoSessionState session, DemoJsonLoader loader) =>
      const [];

  /// Module permissions contributed to `GET api/v1/modules` in demo mode.
  List<DemoModulePermission> get permissions => const [];

  /// Optional: seed form autofill etc. Called once from DemoMode.install.
  void seed(GetIt getIt) {}
}
