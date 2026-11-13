import 'package:core_api/core_api.dart';
import 'package:demo_mode/src/core/demo_envelope.dart';
import 'package:demo_mode/src/core/demo_mock_routes.dart';
import 'package:demo_mode/src/core/demo_module.dart';
import 'package:demo_mode/src/core/mock_api_interceptor.dart';
import 'package:demo_mode/src/core/mock_api_registry.dart';
import 'package:demo_mode/src/demo_modules.dart';
import 'package:get_it/get_it.dart';

/// Entry point the app shell calls once, and only when demo mode is enabled.
abstract final class DemoMode {
  /// Prefills demo form values and answers API calls from in-app fixtures.
  ///
  /// Expects dependencies required by active [DemoModule]s and [CoreApiService] to be registered in [getIt].
  static void install(
    GetIt getIt, {
    List<DemoModule>? modules,
    DemoEnvelope? envelope,
  }) {
    if (envelope != null) {
      DemoEnvelope.use(envelope);
    } else {
      final currentEnvelope = ApiEnvelopes.current;
      if (currentEnvelope is RawEnvelope) {
        DemoEnvelope.use(const RawDemoEnvelope());
      } else if (currentEnvelope is StandardEnvelope) {
        DemoEnvelope.use(const StandardDemoEnvelope());
      } else {
        throw StateError(
          'Unknown active ApiEnvelope implementation (${currentEnvelope.runtimeType}). '
          'Please provide an explicit DemoEnvelope to DemoMode.install(envelope: ...).',
        );
      }
    }

    final activeModules = modules ?? demoModules;
    for (final module in activeModules) {
      module.seed(getIt);
    }
    final mockInterceptor = MockApiInterceptor(
      MockApiRegistry(DemoMockRoutes.all(modules: activeModules)),
    );
    ApiClientRegistry.instance.addInterceptor(mockInterceptor);
    if (getIt.isRegistered<CoreApiService>()) {
      final client = getIt<CoreApiService>();
      if (ApiClientRegistry.instance.primary != client) {
        client.addInterceptor(mockInterceptor);
      }
    }
  }
}
