import 'package:flutter/widgets.dart';
import 'package:auth/l10n/auth_localizations.dart';

/// Extension to make usage of [AuthLocalizations] easier.
/// Instead of `AuthLocalizations.of(context)!`, you can use `context.l10n`.
extension AuthLocalizationsX on BuildContext {
  AuthLocalizations get l10n => AuthLocalizations.of(this)!;
}
