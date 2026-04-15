import 'di/injection.dart';
import 'routes/app_router.dart';
import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:core_api/core_api.dart';
import 'package:core_config/core_config.dart';

class SuperApp extends StatelessWidget {
  const SuperApp({super.key});

  @override
  Widget build(BuildContext context) {
    final config = AppConfig.of(context);

    // Test DI: Get Logger
    final logger = serviceLocator<AppLogger>();
    logger.log('SuperApp initialized in ${config.flavor.name} mode');

    return MaterialApp.router(
      title: config.appName,
      debugShowCheckedModeBanner: config.debugTag,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: AppRouter.router,
    );
  }
}
