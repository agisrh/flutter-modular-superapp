import 'di/injection.dart';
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

    return MaterialApp(
      title: config.appName,
      debugShowCheckedModeBanner: config.debugTag,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: Scaffold(
        appBar: AppBar(title: Text(config.appName)),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Flavor: ${config.flavor.name}'),
              Text('Base URL: ${AppEnv.api.baseUrl()}'),
              Text('Demo Mode: ${AppEnv.features.isDemoMode}'),
            ],
          ),
        ),
      ),
    );
  }
}
