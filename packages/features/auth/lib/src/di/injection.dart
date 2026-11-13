import 'package:auth/src/config/auth_config.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'injection.config.dart';

@InjectableInit(
  initializerName: 'initAuthModule',
  preferRelativeImports: true,
  asExtension: true,
)
void initAuthModule(GetIt getIt, {String? environment}) {
  if (!getIt.isRegistered<AuthConfig>()) {
    getIt.registerLazySingleton<AuthConfig>(AuthConfig.new);
  }
  getIt.initAuthModule(environment: environment);
}
