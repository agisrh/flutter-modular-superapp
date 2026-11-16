import 'package:core_config/core_config.dart';
import 'package:core_storage/core_storage.dart';
import 'package:get_it/get_it.dart';

import '../auth/api_auth_spec_mapper.dart';
import 'api_client.dart';
import 'api_client_registry.dart';

/// Creates one [CoreApiService] per declared service and registers it in [getIt]
/// (as a named instance) and in [clients].
///
/// Each service URL resolves from the override, then the flavor URL, then
/// [globalBaseUrl]. Session services refresh against [globalBaseUrl], the auth host.
void registerApiServices(
  GetIt getIt,
  ApiServiceRegistry services, {
  required AppStorage storage,
  required String globalBaseUrl,
  required Flavor flavor,
  required bool strict,
  ApiClientRegistry? clients,
}) {
  final registry = clients ?? ApiClientRegistry.instance;
  for (final spec in services.specs) {
    final client = CoreApiService.forService(
      baseUrl: resolveServiceBaseUrl(
        spec,
        flavor,
        globalBase: globalBaseUrl,
        strict: strict,
      ),
      auth: apiAuthFromSpec(spec.auth, storage),
      storage: storage,
      refreshBaseUrl: globalBaseUrl,
    );
    getIt.registerSingleton<CoreApiService>(client, instanceName: spec.name);
    registry.registerService(spec.name, client);
  }
}
