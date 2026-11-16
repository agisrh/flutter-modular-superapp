import 'injection.config.dart';

import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

@InjectableInit(
  initializerName: 'initCoreStorageModule',
  preferRelativeImports: true,
  asExtension: true,
)
void initCoreStorageModule(GetIt getIt, {String? environment}) =>
    getIt.initCoreStorageModule(environment: environment);
