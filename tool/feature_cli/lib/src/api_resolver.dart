import 'api_config.dart';
import 'api_validator.dart';
import 'prompter.dart';

class ApiResolveResult {
  const ApiResolveResult({
    this.apiConfig,
    this.headerWarning,
  });

  final FeatureApiConfig? apiConfig;
  final String? headerWarning;
}

class ApiResolver {
  /// Validates API flags before prompter is called.
  static void validateApiFlags({
    required String repoRoot,
    required String name,
    bool? apiHost,
    Map<String, String>? apiUrls,
    String? apiAuth,
    String? apiTokenDefine,
    String? apiHeader,
    String? apiPrefix,
  }) =>
      ApiValidator.validateApiFlags(
        repoRoot: repoRoot,
        name: name,
        apiHost: apiHost,
        apiUrls: apiUrls,
        apiAuth: apiAuth,
        apiTokenDefine: apiTokenDefine,
        apiHeader: apiHeader,
        apiPrefix: apiPrefix,
      );

  static ApiResolveResult resolve({
    required String repoRoot,
    required String name,
    bool? apiHost,
    Map<String, String>? apiUrls,
    String? apiAuth,
    String? apiTokenDefine,
    String? apiHeader,
    String? apiPrefix,
    required Prompter prompter,
  }) {
    validateApiFlags(
      repoRoot: repoRoot,
      name: name,
      apiHost: apiHost,
      apiUrls: apiUrls,
      apiAuth: apiAuth,
      apiTokenDefine: apiTokenDefine,
      apiHeader: apiHeader,
      apiPrefix: apiPrefix,
    );

    final hasAnyApiFlag = apiHost != null ||
        (apiUrls != null && apiUrls.isNotEmpty) ||
        apiAuth != null ||
        apiTokenDefine != null ||
        apiHeader != null ||
        apiPrefix != null;

    bool resolvedApiHost = apiHost ?? false;
    if ((apiUrls != null && apiUrls.isNotEmpty) ||
        apiAuth != null ||
        apiHeader != null ||
        apiTokenDefine != null ||
        apiPrefix != null) {
      resolvedApiHost = true;
    }

    final validFlavors = FeatureApiConfig.readFlavors(repoRoot);
    final resolvedApiUrls = <String, String>{};
    if (apiUrls != null) {
      resolvedApiUrls.addAll(apiUrls);
    }
    String? resolvedApiAuth = apiAuth;
    String? resolvedApiTokenDefine = apiTokenDefine;
    String? resolvedApiHeader = apiHeader;
    String? resolvedApiPrefix = apiPrefix;

    if (prompter.hasTerminal) {
      if (!hasAnyApiFlag) {
        final hostAnswer = prompter
            .prompt(
              'Use a separate API host for this feature? (y/N)',
              defaultValue: 'N',
            )
            .trim()
            .toLowerCase();
        resolvedApiHost = hostAnswer == 'y' || hostAnswer == 'yes';
      }

      if (resolvedApiHost) {
        // Only ask flavor URLs if no --api-url flag was provided
        if (apiUrls == null || apiUrls.isEmpty) {
          for (final flavor in validFlavors) {
            if (!resolvedApiUrls.containsKey(flavor)) {
              final url = prompter
                  .prompt(
                    'URL for $flavor (empty = use the global BASE_URL)',
                    defaultValue: '',
                    required: false,
                  )
                  .trim();
              if (url.isNotEmpty) {
                resolvedApiUrls[flavor] = url;
              }
            }
          }
        }

        if (resolvedApiAuth == null || resolvedApiAuth.isEmpty) {
          while (true) {
            final authInput = prompter
                .prompt(
                  'Auth (session/static/none)',
                  required: true,
                )
                .trim()
                .toLowerCase();
            if (authInput == 'session' ||
                authInput == 'static' ||
                authInput == 'none') {
              resolvedApiAuth = authInput;
              break;
            }
          }
        }

        if (resolvedApiAuth == 'static' &&
            (resolvedApiTokenDefine == null ||
                resolvedApiTokenDefine.isEmpty)) {
          final defaultTokenDefine = '${name.toUpperCase()}_API_TOKEN';
          final defineInput = prompter
              .prompt(
                'Token define name',
                defaultValue: defaultTokenDefine,
              )
              .trim();
          resolvedApiTokenDefine =
              defineInput.isNotEmpty ? defineInput : defaultTokenDefine;
        }
      }
    } else {
      if (resolvedApiHost &&
          (resolvedApiAuth == null || resolvedApiAuth.isEmpty)) {
        throw ArgumentError(
          'Missing required --api-auth (session|static|none) when API host is enabled.',
        );
      }
    }

    if (!resolvedApiHost) {
      return const ApiResolveResult();
    }

    ApiValidator.validateResolvedAuth(
      resolvedApiAuth: resolvedApiAuth!,
      resolvedApiTokenDefine: resolvedApiTokenDefine,
      resolvedApiHeader: resolvedApiHeader,
      resolvedApiPrefix: resolvedApiPrefix,
    );

    String? finalTokenDefine;
    if (resolvedApiAuth == 'static') {
      finalTokenDefine =
          resolvedApiTokenDefine ?? '${name.toUpperCase()}_API_TOKEN';
      if (!RegExp(r'^[A-Z][A-Z0-9_]*$').hasMatch(finalTokenDefine)) {
        throw ArgumentError(
          'Invalid token define name "$finalTokenDefine". Must be uppercase alphanumeric and underscores, starting with a letter.',
        );
      }
    }

    String? headerWarning;
    if (resolvedApiHeader != null) {
      if (!RegExp(r"^[a-zA-Z0-9!#$%&'*+\-.^_`|~]+$")
          .hasMatch(resolvedApiHeader)) {
        throw ArgumentError(
          'Invalid header name "$resolvedApiHeader". Must contain only valid HTTP token characters.',
        );
      }
      headerWarning = FeatureApiConfig.checkHeaderWarning(resolvedApiHeader);
    }

    final cleanBaseUrls = <String, String>{};
    for (final entry in resolvedApiUrls.entries) {
      if (entry.value.isNotEmpty) {
        cleanBaseUrls[entry.key] = entry.value;
      }
    }

    final apiConfig = FeatureApiConfig(
      name: name,
      baseUrls: cleanBaseUrls,
      auth: resolvedApiAuth,
      tokenDefine: finalTokenDefine,
      headerName: resolvedApiHeader,
      prefix: resolvedApiPrefix,
    );

    return ApiResolveResult(
      apiConfig: apiConfig,
      headerWarning: headerWarning,
    );
  }
}
