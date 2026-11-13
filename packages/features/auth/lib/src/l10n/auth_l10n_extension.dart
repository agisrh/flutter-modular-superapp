import 'package:flutter/widgets.dart';
import 'package:auth/l10n/auth_localizations.dart';
import 'package:auth/src/config/login_identifier.dart';

/// Extension to make usage of [AuthLocalizations] easier.
/// Instead of `AuthLocalizations.of(context)!`, you can use `context.l10n`.
extension AuthLocalizationsX on BuildContext {
  AuthLocalizations get l10n => AuthLocalizations.of(this)!;
}

/// Label and hint of the login identifier field.
extension LoginIdentifierL10n on AuthLocalizations {
  String identifierLabel(LoginIdentifier type) => switch (type) {
        LoginIdentifier.username => loginUsernameLabel,
        LoginIdentifier.email => loginEmailLabel,
      };

  String identifierHint(LoginIdentifier type) => switch (type) {
        LoginIdentifier.username => loginUsernameHint,
        LoginIdentifier.email => loginEmailHint,
      };
}
