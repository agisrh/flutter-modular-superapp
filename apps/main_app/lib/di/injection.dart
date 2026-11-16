import 'package:core_api/core_api.dart';
import 'package:core_config/core_config.dart';
import 'package:core_firebase/core_firebase.dart'; // firebase:import
import 'package:core_storage/core_storage.dart';
import 'package:demo_mode/demo_mode.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

import 'injection.config.dart';

final GetIt serviceLocator = GetIt.instance;

@InjectableInit(
  initializerName: 'init',
  preferRelativeImports: true,
  asExtension: true,
)
Future<void> configureDependencies(List<FeatureModule> modules) async {
  ApiEnvelopes.use(const StandardEnvelope());

  final apiServices = ApiServiceRegistry.fromModules(modules);
  // Fail fast on a missing or invalid build configuration (release builds).
  AppEnv.validate(apiServices);
  final String env = AppEnv.flavor.name;

  _initCoreModules(env);
  await serviceLocator<AppStorage>().init();
  _registerApiClients(apiServices);

  // Clear persisted demo tokens on app launch / hot restart so flow starts at login.
  if (AppEnv.features.isDemoMode) {
    await serviceLocator<AppStorage>().logout();
  }
  // firebase:init begin
  await FirebaseInitializer.withStorage(serviceLocator<AppStorage>()).init();
  // firebase:init end

  _registerFeatures(modules, env);
  serviceLocator.init(environment: env);

  // Attach in-app dummy API & demo autofill strictly in demo mode.
  if (AppEnv.features.isDemoMode) {
    DemoMode.install(serviceLocator);
  }
}

void _initCoreModules(String env) {
  initCoreConfigModule(serviceLocator, environment: env);
  initCoreStorageModule(serviceLocator, environment: env);
  initCoreApiModule(serviceLocator, environment: env);
}

/// Registers the primary API client and one client per service declared by a module.
void _registerApiClients(ApiServiceRegistry apiServices) {
  ApiClientRegistry.instance.registerPrimary(serviceLocator<CoreApiService>());
  serviceLocator.registerLazySingleton<ApiServiceRegistry>(() => apiServices);
  registerApiServices(
    serviceLocator,
    apiServices,
    storage: serviceLocator<AppStorage>(),
    globalBaseUrl: AppEnv.api.baseUrl(),
    flavor: AppEnv.flavor,
    strict: AppEnv.requiresBackend,
  );
}

/// Registers the menu entries and every module's own dependencies; no feature is referenced by name.
void _registerFeatures(List<FeatureModule> modules, String env) {
  serviceLocator.registerLazySingleton<FeatureMenuRegistry>(
    () => FeatureMenuRegistry.fromModules(modules),
  );
  for (final module in modules) {
    module.registerDependencies(serviceLocator, environment: env);
  }
}
