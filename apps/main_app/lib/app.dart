import 'di/injection.dart';
import 'routes/app_router.dart';
import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:core_api/core_api.dart';
import 'package:core_config/core_config.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

class SuperApp extends StatelessWidget {
  final List<FeatureModule> modules;

  const SuperApp({super.key, required this.modules});

  @override
  Widget build(BuildContext context) {
    final config = AppConfig.of(context);

    final logger = serviceLocator<AppLogger>();
    logger.log('SuperApp initialized in ${config.flavor.name} mode');

    return MaterialApp.router(
      title: config.appName,
      debugShowCheckedModeBanner: config.debugTag,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: AppRouter.buildRouter(modules),

      // Aggregate delegates from every active module automatically.
      // When a feature is added/removed from app_modules.dart, its
      // translations are included/excluded here with zero extra changes.
      localizationsDelegates: [
        ...modules.expand((m) => m.localizationsDelegates),
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'),
        Locale('id'),
      ],
    );
  }
}
