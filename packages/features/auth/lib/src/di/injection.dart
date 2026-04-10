import 'injection.config.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

@InjectableInit(
  initializerName: 'initAuthModule',
  preferRelativeImports: true,
  asExtension: true,
)
void initAuthModule(GetIt getIt, {String? environment}) =>
    getIt.initAuthModule(environment: environment);
