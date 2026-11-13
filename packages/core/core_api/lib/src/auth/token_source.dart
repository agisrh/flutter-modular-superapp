import 'package:core_storage/core_storage.dart';

/// Strategy for providing authentication tokens.
abstract class TokenSource {
  /// The current token value, or an empty string if none is available.
  String get current;
}

/// Token source backed by [AppStorage] (reads `accessToken`).
class SessionTokenSource implements TokenSource {
  SessionTokenSource(this._storage);

  final AppStorage _storage;

  @override
  String get current => _storage.accessToken;
}

/// Token source providing a static pre-configured token value.
class StaticTokenSource implements TokenSource {
  const StaticTokenSource(this.value);

  final String value;

  @override
  String get current => value;
}
