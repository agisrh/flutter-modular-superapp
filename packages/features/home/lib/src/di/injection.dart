import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

import 'injection.config.dart';

@InjectableInit(
    initializerName: 'initHomeModule',
    preferRelativeImports: true,
    asExtension: true)
void initHomeModule(GetIt getIt, {String? environment}) =>
    getIt.initHomeModule(environment: environment);
