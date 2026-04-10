import 'package:auth/auth.dart';
import 'package:get_it/get_it.dart';
import 'package:core_api/core_api.dart';
import 'package:injectable/injectable.dart';
import 'package:core_config/core_config.dart';

import 'injection.config.dart';

final GetIt serviceLocator = GetIt.instance;

@InjectableInit(initializerName: 'init', preferRelativeImports: true, asExtension: true)
Future<void> configureDependencies() async {
  // Ambil nama environment dari flavor saat ini (development, staging, atau production)
  final String env = AppEnv.flavor.name;

  // 1. Initialize Core Modules dengan environment yang sesuai
  initCoreConfigModule(serviceLocator, environment: env);
  initCoreApiModule(serviceLocator, environment: env);

  // 2. Initialize Feature Modules
  initAuthModule(serviceLocator, environment: env);

  // 3. Initialize Main App Dependencies
  serviceLocator.init(environment: env);
}
