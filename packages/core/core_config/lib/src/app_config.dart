import 'app_env.dart';

import 'package:flutter/material.dart';

class AppConfig extends InheritedWidget {
  const AppConfig({
    super.key,
    required this.appName,
    required this.flavor,
    this.debugTag = false,
    this.initialRoute = '/',
    required super.child,
  });

  final String appName;
  final Flavor flavor;
  final bool debugTag;
  final String initialRoute;

  static AppConfig of(BuildContext context) {
    final result = context.dependOnInheritedWidgetOfExactType<AppConfig>();
    assert(result != null, 'No AppConfig found in context');
    return result!;
  }

  @override
  bool updateShouldNotify(InheritedWidget oldWidget) => false;
}
