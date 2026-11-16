import 'package:demo_mode/src/core/demo_module.dart';
// feature-registry:demo-imports begin
import 'package:demo_mode/src/modules/auth/auth_demo_module.dart';
import 'package:demo_mode/src/modules/home/home_demo_module.dart';

// feature-registry:demo-imports end

/// Every demo module active in demo mode. One entry per feature.
final List<DemoModule> demoModules = <DemoModule>[
  // feature-registry:demo-modules begin
  AuthDemoModule(),
  HomeDemoModule(),
  // feature-registry:demo-modules end
];
