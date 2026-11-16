import 'injection.config.dart';

import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

@InjectableInit(
  initializerName: 'initCoreConfigModule',
  preferRelativeImports: true,
  asExtension: true,
)
void initCoreConfigModule(GetIt getIt, {String? environment}) =>
    getIt.initCoreConfigModule(environment: environment);
