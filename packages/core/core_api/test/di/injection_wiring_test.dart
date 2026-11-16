import 'package:core_api/core_api.dart';
import 'package:core_api/src/interceptors/auth_interceptor.dart';
import 'package:core_storage/core_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

class _Storage implements AppStorage {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// The generated injection config must be able to build everything it registers from what the
/// app registers before it. A parameter that injectable asks GetIt for, but that nobody registers,
/// only fails when the app starts.
void main() {
  for (final environment in ['development', 'staging', 'production']) {
    test(
        'the $environment environment builds the auth interceptor and the primary client',
        () {
      final getIt = GetIt.asNewInstance()
        ..registerSingleton<AppStorage>(_Storage());
      initCoreApiModule(getIt, environment: environment);

      expect(getIt<CoreAuthInterceptor>(), isA<CoreAuthInterceptor>());
      expect(getIt<CoreApiService>(), isA<CoreApiService>());
      expect(getIt<AppLogger>(), isA<AppLogger>());
    });
  }
}
