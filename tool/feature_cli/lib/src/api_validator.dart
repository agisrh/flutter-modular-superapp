import 'api_config.dart';

class ApiValidator {
  static void validateApiFlags({
    required String repoRoot,
    required String name,
    bool? apiHost,
    Map<String, String>? apiUrls,
    String? apiAuth,
    String? apiTokenDefine,
    String? apiHeader,
    String? apiPrefix,
  }) {
    final validFlavors = FeatureApiConfig.readFlavors(repoRoot);

    if (apiHost == false) {
      if ((apiUrls != null && apiUrls.isNotEmpty) ||
          apiAuth != null ||
          apiTokenDefine != null ||
          apiHeader != null ||
          apiPrefix != null) {
        throw ArgumentError(
            'Cannot specify API options when api-host is false.');
      }
    }

    if (apiAuth != null) {
      if (apiAuth != 'session' && apiAuth != 'static' && apiAuth != 'none') {
        throw ArgumentError(
          'Invalid --api-auth "$apiAuth". Must be session, static, or none.',
        );
      }
      if (apiAuth != 'static' && apiTokenDefine != null) {
        throw ArgumentError(
          'Option --api-token-define is only allowed for static auth.',
        );
      }
      if (apiAuth == 'none' && apiHeader != null) {
        throw ArgumentError(
          'Option --api-header is not allowed for auth none.',
        );
      }
      if (apiAuth == 'none' && apiPrefix != null) {
        throw ArgumentError(
          'Option --api-prefix is not allowed for auth none.',
        );
      }
    }

    if (apiTokenDefine != null) {
      if (!RegExp(r'^[A-Z][A-Z0-9_]*$').hasMatch(apiTokenDefine)) {
        throw ArgumentError(
          'Invalid token define name "$apiTokenDefine". Must be uppercase alphanumeric and underscores, starting with a letter.',
        );
      }
    }

    if (apiHeader != null) {
      if (!RegExp(r"^[a-zA-Z0-9!#$%&'*+\-.^_`|~]+$").hasMatch(apiHeader)) {
        throw ArgumentError(
          'Invalid header name "$apiHeader". Must contain only valid HTTP token characters.',
        );
      }
    }

    if (apiUrls != null) {
      for (final entry in apiUrls.entries) {
        final flavor = entry.key;
        final url = entry.value;

        if (!validFlavors.contains(flavor)) {
          throw ArgumentError(
            'Unknown flavor "$flavor". Valid flavors: ${validFlavors.join(', ')}.',
          );
        }

        if (url.isNotEmpty) {
          final uri = Uri.tryParse(url);
          if (uri == null ||
              !uri.hasScheme ||
              (uri.scheme != 'http' && uri.scheme != 'https') ||
              uri.host.isEmpty) {
            throw ArgumentError(
              'Invalid URL "$url" for flavor "$flavor". Must be an absolute http(s) URL with host.',
            );
          }
          if (flavor == 'production' && uri.scheme != 'https') {
            throw ArgumentError(
              'Production URL must use https: "$url".',
            );
          }
        }
      }
    }
  }

  static void validateResolvedAuth({
    required String resolvedApiAuth,
    String? resolvedApiTokenDefine,
    String? resolvedApiHeader,
    String? resolvedApiPrefix,
  }) {
    if (resolvedApiAuth != 'session' &&
        resolvedApiAuth != 'static' &&
        resolvedApiAuth != 'none') {
      throw ArgumentError(
        'Invalid --api-auth "$resolvedApiAuth". Must be session, static, or none.',
      );
    }
    if (resolvedApiAuth != 'static' && resolvedApiTokenDefine != null) {
      throw ArgumentError(
        'Option --api-token-define is only allowed for static auth.',
      );
    }
    if (resolvedApiAuth == 'none' && resolvedApiHeader != null) {
      throw ArgumentError(
        'Option --api-header is not allowed for auth none.',
      );
    }
    if (resolvedApiAuth == 'none' && resolvedApiPrefix != null) {
      throw ArgumentError(
        'Option --api-prefix is not allowed for auth none.',
      );
    }
  }
}
