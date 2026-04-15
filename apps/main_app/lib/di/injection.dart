import 'package:get_it/get_it.dart';
import 'package:core_api/core_api.dart';
import 'package:injectable/injectable.dart';
import 'package:core_config/core_config.dart';
import 'package:core_storage/core_storage.dart';

import 'injection.config.dart';

final GetIt serviceLocator = GetIt.instance;

@InjectableInit(initializerName: 'init', preferRelativeImports: true, asExtension: true)
Future<void> configureDependencies(List<FeatureModule> modules) async {
  // Get environment name (development, staging, or production)
  final String env = AppEnv.flavor.name;

  // Initialize Core Modules with environment that suits
  initCoreConfigModule(serviceLocator, environment: env);
  initCoreStorageModule(serviceLocator, environment: env);
  initCoreApiModule(serviceLocator, environment: env);

  // Initialize Local Storage
  await serviceLocator<AppStorage>().init();

  // Initialize Firebase (dependencies resolved via DI)
  await serviceLocator<FirebaseInitializer>().init();

  // Initialize Feature Modules dynamically — no hardcoded feature references
  for (final module in modules) {
    module.registerDependencies(serviceLocator, environment: env);
  }

  // Initialize Main App Dependencies
  serviceLocator.init(environment: env);
}
