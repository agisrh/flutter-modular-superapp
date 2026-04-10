import 'injection.config.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

@InjectableInit(
  initializerName: 'initProfileModule',
  preferRelativeImports: true,
  asExtension: true,
)
void configureinitProfileModule(GetIt getIt) => getIt.initProfileModule();
