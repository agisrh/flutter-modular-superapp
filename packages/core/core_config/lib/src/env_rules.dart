import 'package:core_config/src/api_service_registry.dart';
import 'package:core_config/src/api_service_spec.dart';
import 'package:core_config/src/app_env.dart';

/// Thrown at startup when the build configuration is missing or invalid.
class EnvConfigException implements Exception {
  const EnvConfigException(this.problems);

  final List<String> problems;

  @override
  String toString() =>
      'EnvConfigException: invalid build configuration:\n${problems.map((p) => '  - $p').join('\n')}';
}

/// Validation rules behind [AppEnv], kept pure so they can be unit tested
/// (dart-define values are compile-time constants).
///
/// [strict] is true in release builds: a missing value fails loudly instead of
/// silently falling back to a development default.
abstract final class EnvRules {
  static const defaultLocalBox = 'app_box';

  /// Returns the normalized base URL (with a trailing slash), or throws.
  static String resolveBaseUrl(
    String raw, {
    required String fallback,
    required bool strict,
  }) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      if (strict) {
        throw const EnvConfigException(['BASE_URL is not set.']);
      }
      return _withSlash(fallback);
    }
    final problem = baseUrlProblem(trimmed, strict: strict);
    if (problem != null) throw EnvConfigException([problem]);
    return _withSlash(trimmed);
  }

  /// Describes why [value] is not a usable base URL, or null when it is fine.
  static String? baseUrlProblem(String value, {required bool strict}) =>
      _checkUrlProblem(value, label: 'BASE_URL', strict: strict);

  /// Describes why [value] is not a usable base URL for [serviceName], or null when it is fine.
  static String? serviceBaseUrlProblem(
    String serviceName,
    String value, {
    required bool strict,
  }) =>
      _checkUrlProblem(
        value,
        label: 'API service "$serviceName" base URL',
        strict: strict,
      );

  static String? _checkUrlProblem(
    String value, {
    required String label,
    required bool strict,
  }) {
    final uri = Uri.tryParse(value);
    final isAbsolute = uri != null &&
        uri.hasScheme &&
        uri.host.isNotEmpty &&
        (uri.scheme == 'http' || uri.scheme == 'https');
    if (!isAbsolute) {
      return '$label "$value" must be an absolute http(s) URL.';
    }
    if (strict && uri.scheme != 'https') {
      return '$label "$value" must use https in release builds.';
    }
    return null;
  }

  /// Resolves an API service's base URL using the precedence:
  /// 1. [ApiServiceSpec.baseUrlOverride] (if non-empty)
  /// 2. [ApiServiceSpec.baseUrls] for [flavor] (if present and non-empty)
  /// 3. [globalBase]
  static String resolveServiceBaseUrl(
    ApiServiceSpec spec,
    Flavor flavor, {
    required String globalBase,
    required bool strict,
  }) {
    final override = spec.baseUrlOverride.trim();
    final flavorUrl = spec.baseUrls[flavor]?.trim();
    final String chosen;
    if (override.isNotEmpty) {
      chosen = override;
    } else if (flavorUrl != null && flavorUrl.isNotEmpty) {
      chosen = flavorUrl;
    } else {
      chosen = globalBase.trim();
    }

    if (chosen.isEmpty) {
      if (strict) {
        throw EnvConfigException([
          'API service "${spec.name}" base URL is not set.',
        ]);
      }
      return _withSlash(
          globalBase.isEmpty ? 'https://example.invalid' : globalBase);
    }

    final problem = serviceBaseUrlProblem(spec.name, chosen, strict: strict);
    if (problem != null) throw EnvConfigException([problem]);
    return _withSlash(chosen);
  }

  static Flavor resolveFlavor(String raw, {required bool strict}) {
    final name = raw.trim();
    for (final flavor in Flavor.values) {
      if (flavor.name == name) return flavor;
    }
    if (strict) {
      throw EnvConfigException([
        name.isEmpty
            ? 'FLAVOR is not set.'
            : 'FLAVOR "$name" is unknown (expected one of ${Flavor.values.map((f) => f.name).join(', ')}).',
      ]);
    }
    return Flavor.development;
  }

  static String resolveLocalBox(String raw, {required bool strict}) {
    final name = raw.trim();
    if (name.isNotEmpty) return name;
    if (strict) throw const EnvConfigException(['LOCAL_STORAGE is not set.']);
    return defaultLocalBox;
  }

  /// Collects every problem at once so a misconfigured build reports them all.
  static List<String> validate({
    required String baseUrl,
    required String flavor,
    required String localBox,
    required bool strict,
    bool? baseUrlStrict,
    ApiServiceRegistry? serviceRegistry,
  }) {
    final problems = <String>[];
    void check(void Function() rule) {
      try {
        rule();
      } on EnvConfigException catch (e) {
        problems.addAll(e.problems);
      }
    }

    check(() => resolveBaseUrl(baseUrl,
        fallback: 'https://example.invalid', strict: baseUrlStrict ?? strict));
    check(() => resolveFlavor(flavor, strict: strict));
    check(() => resolveLocalBox(localBox, strict: strict));

    if (serviceRegistry != null) {
      final flavorValue = resolveFlavor(flavor, strict: false);
      final globalEffective = baseUrl.trim();
      final backendRequired = baseUrlStrict ?? strict;
      for (final spec in serviceRegistry.specs) {
        check(() => resolveServiceBaseUrl(
              spec,
              flavorValue,
              globalBase: globalEffective,
              strict: backendRequired,
            ));
        if (backendRequired &&
            spec.auth.type == ApiAuthType.staticToken &&
            (spec.auth.token == null || spec.auth.token!.trim().isEmpty)) {
          problems.add(
            'API service "${spec.name}" static token is not set.',
          );
        }
      }
    }

    return problems;
  }

  static String _withSlash(String url) => url.endsWith('/') ? url : '$url/';
}

/// Pure function resolving an API service's base URL using the precedence:
/// 1. [ApiServiceSpec.baseUrlOverride]
/// 2. [ApiServiceSpec.baseUrls] for [flavor]
/// 3. [globalBase]
String resolveServiceBaseUrl(
  ApiServiceSpec spec,
  Flavor flavor, {
  required String globalBase,
  required bool strict,
}) =>
    EnvRules.resolveServiceBaseUrl(
      spec,
      flavor,
      globalBase: globalBase,
      strict: strict,
    );
