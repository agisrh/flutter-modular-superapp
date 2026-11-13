import 'dart:async';
import 'di/injection.dart';
import 'routes/app_router.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:core_api/core_api.dart' hide State;
import 'package:core_config/core_config.dart';
import 'package:core_ui/core_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:tecta_inspector/tecta_inspector.dart';

class SuperApp extends StatefulWidget {
  static const fontFamily = 'GoogleSans';

  /// Brand colors for Super App. Change brand colors here.
  static final primaryColor = AppColors.brand.blue;
  static final secondaryColor = AppColors.brand.blueDark;

  /// Default icon style for Super App.
  static const iconStyle = SolarIconStyle.linear;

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

  ThemeData _buildTheme(Brightness brightness) {
    final base = AppTheme.build(
      brightness: brightness,
      primaryColor: SuperApp.primaryColor,
      secondaryColor: SuperApp.secondaryColor,
    );
    final isLight = brightness == Brightness.light;
    return base.copyWith(
      scaffoldBackgroundColor: isLight ? AppColors.surface.canvas : null,
      canvasColor: isLight ? AppColors.surface.white : null,
      dividerColor: isLight ? AppColors.line.soft : null,
      colorScheme: isLight
          ? base.colorScheme.copyWith(
              primary: SuperApp.primaryColor,
              primaryContainer: AppColors.brand.blueTint,
              secondary: SuperApp.secondaryColor,
              secondaryContainer: AppColors.brand.blueTint2,
              surface: AppColors.surface.white,
              onSurface: AppColors.ink.c900,
              onSurfaceVariant: AppColors.ink.c500,
              outline: AppColors.line.control,
              outlineVariant: AppColors.line.soft,
              error: AppColors.red.main,
              errorContainer: AppColors.red.tint,
            )
          : base.colorScheme,
      textTheme: _applyAppTextTheme(
        base.textTheme,
        bodyColor: isLight ? AppColors.ink.c900 : null,
        displayColor: isLight ? AppColors.ink.c900 : null,
      ),
      primaryTextTheme: _applyAppTextTheme(base.primaryTextTheme),
    );
  }

  TextTheme _applyAppTextTheme(
    TextTheme source, {
    Color? bodyColor,
    Color? displayColor,
  }) {
    return TextTheme(
      displayLarge: _withAppFont(source.displayLarge, color: displayColor),
      displayMedium: _withAppFont(source.displayMedium, color: displayColor),
      displaySmall: _withAppFont(source.displaySmall, color: displayColor),
      headlineLarge: _withAppFont(source.headlineLarge, color: displayColor),
      headlineMedium: _withAppFont(source.headlineMedium, color: displayColor),
      headlineSmall: _withAppFont(source.headlineSmall, color: bodyColor),
      titleLarge: _withAppFont(source.titleLarge, color: bodyColor),
      titleMedium: _withAppFont(source.titleMedium, color: bodyColor),
      titleSmall: _withAppFont(source.titleSmall, color: bodyColor),
      bodyLarge: _withAppFont(source.bodyLarge, color: bodyColor),
      bodyMedium: _withAppFont(source.bodyMedium, color: bodyColor),
      bodySmall: _withAppFont(source.bodySmall, color: bodyColor),
      labelLarge: _withAppFont(source.labelLarge, color: bodyColor),
      labelMedium: _withAppFont(source.labelMedium, color: bodyColor),
      labelSmall: _withAppFont(source.labelSmall, color: bodyColor),
    );
  }

  /// Rebuilds [style] with [SuperApp.fontFamily] and no `package`
  /// prefix so `tecta_ui`'s `package: 'tecta_ui'` does not break font lookup.
  TextStyle? _withAppFont(TextStyle? style, {Color? color}) {
    if (style == null) return null;
    return TextStyle(
      inherit: style.inherit,
      color: style.foreground == null ? (color ?? style.color) : null,
      backgroundColor: style.background == null ? style.backgroundColor : null,
      fontSize: style.fontSize,
      fontWeight: style.fontWeight,
      fontStyle: style.fontStyle,
      letterSpacing: style.letterSpacing,
      wordSpacing: style.wordSpacing,
      textBaseline: style.textBaseline,
      height: style.height,
      leadingDistribution: style.leadingDistribution,
      locale: style.locale,
      foreground: style.foreground,
      background: style.background,
      shadows: style.shadows,
      fontFeatures: style.fontFeatures,
      fontVariations: style.fontVariations,
      decoration: style.decoration,
      decorationColor: style.decorationColor,
      decorationStyle: style.decorationStyle,
      decorationThickness: style.decorationThickness,
      debugLabel: style.debugLabel,
      fontFamily: SuperApp.fontFamily,
      fontFamilyFallback: style.fontFamilyFallback,
      overflow: style.overflow,
    );
  }

  @override
  Widget build(BuildContext context) {
    final config = AppConfig.of(context);

    final logger = serviceLocator<AppLogger>();
    logger.log('SuperApp initialized in ${config.flavor.name} mode');

    return MaterialApp.router(
      title: config.appName,
      debugShowCheckedModeBanner: config.debugTag,
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      themeMode: ThemeMode.light,
      routerConfig: _router,
      builder: (context, child) => SolarIconTheme(
        style: SuperApp.iconStyle,
        child: TcInspectorOverlay(child: child ?? const SizedBox()),
      ),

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
