import 'dart:io';
import 'package:path/path.dart' as p;

class FeatureApiConfig {
  const FeatureApiConfig({
    required this.name,
    required this.auth,
    this.baseUrls = const {},
    this.tokenDefine,
    this.headerName,
    this.prefix,
  });

  final String name;
  final String auth;
  final Map<String, String> baseUrls;
  final String? tokenDefine;
  final String? headerName;
  final String? prefix;

  static List<String> readFlavors(String repoRoot) {
    final envFile = File(p.join(
      repoRoot,
      'packages',
      'core',
      'core_config',
      'lib',
      'src',
      'app_env.dart',
    ));
    if (!envFile.existsSync()) {
      return const ['development', 'production'];
    }
    final content = envFile.readAsStringSync();
    final match = RegExp(r'enum Flavor\s*\{([^}]*)\}').firstMatch(content);
    if (match == null) return const ['development', 'production'];
    final body = match.group(1)!;
    return body
        .split(',')
        .map((e) => e.trim())
        .where((e) =>
            e.isNotEmpty &&
            !e.startsWith('//') &&
            RegExp(r'^[a-zA-Z_]\w*$').hasMatch(e))
        .toList();
  }

  static String? checkHeaderWarning(String header) {
    final lower = header.toLowerCase();
    final hasSensitive = lower.contains('authorization') ||
        lower.contains('token') ||
        lower.contains('secret') ||
        lower.contains('pin') ||
        lower.contains('cookie');
    if (!hasSensitive) {
      return 'Warning: header "$header" does not contain "authorization", "token", "secret", "pin" or "cookie", so the inspector log will not mask its value.';
    }
    return null;
  }

  String renderBaseUrls() {
    if (baseUrls.isEmpty) return '{}';
    final entries = baseUrls.entries
        .map((e) => 'Flavor.${e.key}: \'${e.value}\'')
        .join(', ');
    return '{$entries}';
  }

  String renderAuthSpec(String featureName) {
    final params = <String>[];
    if (auth == 'session') {
      if (headerName != null && headerName!.isNotEmpty) {
        params.add("headerName: '$headerName'");
      }
      if (prefix != null && prefix!.isNotEmpty) {
        params.add("prefix: '$prefix'");
      }
      final args = params.join(', ');
      return 'ApiAuthSpec.session($args)';
    } else if (auth == 'static') {
      final def = tokenDefine ?? '${featureName.toUpperCase()}_API_TOKEN';
      params.add("token: String.fromEnvironment('$def')");
      if (headerName != null && headerName!.isNotEmpty) {
        params.add("headerName: '$headerName'");
      }
      if (prefix != null && prefix!.isNotEmpty) {
        params.add("prefix: '$prefix'");
      }
      final args = params.join(', ');
      return 'ApiAuthSpec.staticToken($args)';
    } else {
      return 'ApiAuthSpec.none()';
    }
  }
}
