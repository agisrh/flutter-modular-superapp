import 'dart:async';
import 'di/injection.dart';
import 'routes/app_router.dart';
import 'package:kalogkit/kalogkit.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:core_api/core_api.dart' hide State;
import 'package:core_config/core_config.dart';
import 'package:flutter_localizations/flutter_localizations.dart';


class SuperApp extends StatefulWidget {
  final List<FeatureModule> modules;

  const SuperApp({super.key, required this.modules});

  @override
  State<SuperApp> createState() => _SuperAppState();
}

class _SuperAppState extends State<SuperApp> {
  late final GoRouter _router;
  late final StreamSubscription<SessionEvent> _sessionSubscription;

  @override
  void initState() {
    super.initState();
    _router = AppRouter.buildRouter(widget.modules);

    // Listen for session expiry events broadcasted by CoreAuthInterceptor.
    // When a 401 occurs on a protected endpoint, clear state and go to login.
    _sessionSubscription = SessionEventBus.instance.stream.listen((event) {
      if (event is SessionExpired) {
        _router.go('/login');
      }
    });
  }

  @override
  void dispose() {
    _sessionSubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final config = AppConfig.of(context);

    final logger = serviceLocator<AppLogger>();
    logger.log('SuperApp initialized in ${config.flavor.name} mode');

    return MaterialApp.router(
      title: config.appName,
      debugShowCheckedModeBanner: config.debugTag,
      theme: KalogkitTheme.lightTheme,
      darkTheme: KalogkitTheme.darkTheme,
      themeMode: ThemeMode.system,
      routerConfig: _router,

      // Aggregate delegates from every active module automatically.
      // When a feature is added/removed from app_modules.dart, its
      // translations are included/excluded here with zero extra changes.
      localizationsDelegates: [
        ...widget.modules.expand((m) => m.localizationsDelegates),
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
