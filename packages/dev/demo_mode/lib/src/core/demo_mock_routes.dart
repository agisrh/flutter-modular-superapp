import 'package:demo_mode/src/core/demo_json_loader.dart';
import 'package:demo_mode/src/core/demo_module.dart';
import 'package:demo_mode/src/core/demo_session_state.dart';
import 'package:demo_mode/src/core/mock_api_registry.dart';
import 'package:demo_mode/src/demo_modules.dart';

/// Aggregates all per-module mock routes for registration in [MockApiRegistry].
abstract final class DemoMockRoutes {
  static List<MockApiRoute> all({
    DemoSessionState? session,
    DemoJsonLoader? jsonLoader,
    List<DemoModule>? modules,
  }) {
    final activeModules = modules ?? demoModules;
    final activeSession = session ?? DemoSessionState();
    final loader = jsonLoader ?? DemoJsonLoader(modules: activeModules);

    final aggregatedPermissions = [
      for (final module in activeModules) ...module.permissions,
    ];
    if (activeSession.modulePermissions.isEmpty &&
        aggregatedPermissions.isNotEmpty) {
      activeSession.modulePermissions.addAll(aggregatedPermissions);
    }

    return [
      for (final module in activeModules)
        ...module.routes(activeSession, loader),
    ];
  }
}
