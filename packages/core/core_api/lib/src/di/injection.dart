import 'injection.config.dart';

import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

@InjectableInit(
  initializerName: 'initCoreApiModule',
  preferRelativeImports: true,
  asExtension: true,
)
void initCoreApiModule(GetIt getIt, {String? environment}) =>
    getIt.initCoreApiModule(environment: environment);
