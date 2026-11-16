import 'package:flutter/services.dart';

/// What the user types to sign in. It decides the field name in the login request body, the
/// keyboard and the validation; the labels come from l10n.
enum LoginIdentifier {
  username(requestKey: 'username', keyboardType: TextInputType.text),
  email(requestKey: 'email', keyboardType: TextInputType.emailAddress);

  const LoginIdentifier({required this.requestKey, required this.keyboardType});

  /// Field name sent to the login endpoint.
  final String requestKey;

  final TextInputType keyboardType;

  /// Whether [value] is acceptable to submit.
  bool isValid(String value) {
    final text = value.trim();
    if (text.isEmpty) return false;
    return switch (this) {
      LoginIdentifier.username => true,
      LoginIdentifier.email =>
        RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text),
    };
  }
}
