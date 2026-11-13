import 'package:demo_mode/src/core/demo_module.dart';
import 'package:demo_mode/src/modules/auth/auth_form_seed.dart';

/// Holds per-session state shared across demo module handlers.
class DemoSessionState {
  DemoSessionState({
    this.activeUsername = AuthFormSeed.username,
    List<DemoModulePermission>? modulePermissions,
  }) : modulePermissions = modulePermissions != null
            ? List.from(modulePermissions)
            : <DemoModulePermission>[];

  String activeUsername;
  List<DemoModulePermission> modulePermissions;
  int _tokenCounter = 0;

  String nextAccessToken() {
    _tokenCounter++;
    return 'demo-access-$activeUsername-$_tokenCounter';
  }

  String nextRefreshToken() {
    return 'demo-refresh-$activeUsername-$_tokenCounter';
  }
}
