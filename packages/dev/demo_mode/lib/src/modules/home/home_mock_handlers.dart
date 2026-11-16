import 'package:demo_mode/src/core/demo_envelope.dart';
import 'package:demo_mode/src/core/demo_json_loader.dart';
import 'package:demo_mode/src/core/demo_scenarios.dart';
import 'package:demo_mode/src/core/demo_session_state.dart';
import 'package:demo_mode/src/core/mock_api_registry.dart';

/// Mock endpoint handlers for Home / Module permissions.
class HomeMockHandlers {
  HomeMockHandlers(this._session, this._loader);

  final DemoSessionState _session;
  final DemoJsonLoader _loader;

  List<MockApiRoute> get routes => [
        MockApiRoute(
          method: 'GET',
          path: 'api/v1/modules',
          handler: _handleModules,
        ),
      ];

  Future<MockApiResponse> _handleModules(MockApiRequest request) async {
    final scenario = request.queryParameters['scenario'];

    if (scenario == 'error' ||
        _session.activeAccount == DemoScenarios.errorModulesIdentifier) {
      return DemoEnvelope.error(
        statusCode: 500,
        code: 'MODULE_SERVICE_UNAVAILABLE',
        message: 'Failed to load the module list. Please try again.',
        meta: const {
          'requestId': 'demo-modules-err-500',
          'path': '/api/v1/modules',
        },
      );
    }

    if (scenario == 'empty' ||
        _session.activeAccount == DemoScenarios.emptyModulesIdentifier) {
      final data = await _loader.load('home/modules_200_empty.json');
      return DemoEnvelope.ok(
        data,
        message: 'No active modules for this account.',
        meta: const {
          'requestId': 'demo-modules-empty-001',
        },
      );
    }

    final items = [
      for (final perm in _session.modulePermissions)
        {
          'code': perm.code,
          'enabled': perm.enabled,
          if (perm.order != null) 'order': perm.order,
        },
    ];

    return DemoEnvelope.ok(
      {'items': items},
      message: 'Modules loaded.',
      meta: {
        'requestId': 'demo-modules-200',
        'timestamp': DateTime.now().toUtc().toIso8601String(),
      },
    );
  }
}
