import 'package:demo_mode/src/core/demo_module.dart';
import 'package:demo_mode/src/modules/auth/auth_form_seed.dart';

/// Holds per-session state shared across demo module handlers.
class DemoSessionState {
  DemoSessionState({
    this.activeAccount = AuthFormSeed.identifier,
    List<DemoModulePermission>? modulePermissions,
  }) : modulePermissions = modulePermissions != null
            ? List.from(modulePermissions)
            : <DemoModulePermission>[];

  String activeAccount;
  List<DemoModulePermission> modulePermissions;
  int _tokenCounter = 0;

  String nextAccessToken() {
    _tokenCounter++;
    return 'demo-access-$activeAccount-$_tokenCounter';
  }

  String nextRefreshToken() {
    return 'demo-refresh-$activeAccount-$_tokenCounter';
  }
}
