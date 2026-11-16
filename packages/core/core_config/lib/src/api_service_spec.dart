import 'app_env.dart';

/// Authentication policy type for an API service.
enum ApiAuthType {
  session,
  staticToken,
  none,
}

/// Pure data specification of authentication requirements for an API service.
///
/// Decoupled from Dio and `core_api`. Mapped to concrete `ApiAuth` in `core_api`.
class ApiAuthSpec {
  const ApiAuthSpec.session({
    this.headerName,
    this.prefix,
  })  : type = ApiAuthType.session,
        token = null;

  const ApiAuthSpec.staticToken({
    required String this.token,
    this.headerName,
    this.prefix,
  }) : type = ApiAuthType.staticToken;

  const ApiAuthSpec.none()
      : type = ApiAuthType.none,
        token = null,
        headerName = null,
        prefix = null;

  final ApiAuthType type;
  final String? token;
  final String? headerName;
  final String? prefix;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ApiAuthSpec &&
          runtimeType == other.runtimeType &&
          type == other.type &&
          token == other.token &&
          headerName == other.headerName &&
          prefix == other.prefix;

  @override
  int get hashCode => Object.hash(type, token, headerName, prefix);
}

/// Specification of an API service declared by a feature module.
class ApiServiceSpec {
  const ApiServiceSpec({
    required this.name,
    required this.auth,
    this.baseUrls = const {},
    this.baseUrlOverride = '',
  });

  /// Service name in lowercase (e.g. `'orders'`, `'reports'`), used as the
  /// GetIt `instanceName` for dependency injection.
  ///
  /// Must match `^[a-z][a-z0-9_]*$`.
  final String name;

  /// Per-flavor base URLs for this service.
  final Map<Flavor, String> baseUrls;

  /// Optional runtime override, typically populated via
  /// `String.fromEnvironment('<SERVICE>_BASE_URL')` in feature code.
  final String baseUrlOverride;

  /// Authentication policy for requests to this service.
  final ApiAuthSpec auth;

  static final _nameRegex = RegExp(r'^[a-z][a-z0-9_]*$');

  /// Validates whether [name] conforms to `^[a-z][a-z0-9_]*$`.
  static bool isValidName(String name) => _nameRegex.hasMatch(name);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ApiServiceSpec &&
          runtimeType == other.runtimeType &&
          name == other.name &&
          baseUrlOverride == other.baseUrlOverride &&
          auth == other.auth;

  @override
  int get hashCode => Object.hash(name, baseUrlOverride, auth);
}
