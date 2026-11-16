import 'dart:io';
import 'package:path/path.dart' as p;

class TemplateFile {
  const TemplateFile({
    required this.relativePath,
    required this.content,
    this.seedOnly = false,
    this.noSeedOnly = false,
    this.apiOnly = false,
  });

  /// Relative path with placeholders like `packages/features/{{name}}/lib/{{name}}.dart`
  final String relativePath;
  final String content;
  final bool seedOnly;
  final bool noSeedOnly;
  final bool apiOnly;

  String resolvePath(String name, String pascalName) {
    return relativePath
        .replaceAll('{{name}}', name)
        .replaceAll('{{Name}}', pascalName);
  }

  String render(
    String name,
    String pascalName, {
    Map<String, String> variables = const {},
  }) {
    var rendered = content;
    for (final entry in variables.entries) {
      rendered = rendered.replaceAll('{{${entry.key}}}', entry.value);
    }
    rendered = rendered
        .replaceAll('{{name}}', name)
        .replaceAll('{{Name}}', pascalName)
        .replaceAll('{{NAME}}', name.toUpperCase());

    if (rendered.contains('{{')) {
      throw StateError(
        'Unresolved template placeholder found in rendered content for $relativePath.',
      );
    }
    return rendered;
  }
}

class FeatureTemplates {
  /// Loads templates from directory `tool/feature_cli/templates` on disk.
  /// Throws [FileSystemException] if the templates directory does not exist.
  static List<TemplateFile> getTemplates({
    required String repoRoot,
    required bool includeSeed,
    bool includeApi = false,
  }) {
    final templatesDir =
        Directory(p.join(repoRoot, 'tool', 'feature_cli', 'templates'));
    if (!templatesDir.existsSync()) {
      throw FileSystemException(
        'Templates directory not found: ${templatesDir.path}',
        templatesDir.path,
      );
    }

    final all = _loadFromDisk(templatesDir);
    if (all.isEmpty) {
      throw StateError(
        'No templates found in directory: ${templatesDir.path}',
      );
    }

    return all.where((t) {
      if (t.seedOnly && !includeSeed) return false;
      if (t.noSeedOnly && includeSeed) return false;
      if (t.apiOnly && !includeApi) return false;
      return true;
    }).toList();
  }

  static List<TemplateFile> _loadFromDisk(Directory templatesDir) {
    final list = <TemplateFile>[];
    for (final entity in templatesDir.listSync(recursive: true)) {
      if (entity is File && entity.path.endsWith('.tmpl')) {
        final rel = p.relative(entity.path, from: templatesDir.path);
        // rel: e.g. "feature/pubspec.yaml.tmpl" or "demo/lib/{{name}}_demo_module_seed.dart.tmpl"
        final isSeed = rel.contains('_config.') || rel.contains('_seed.');
        final isNoSeedOnly = rel == 'feature/lib/{{name}}.dart.tmpl' ||
            rel == 'demo/lib/{{name}}_demo_module.dart.tmpl';
        final isApiOnly = rel.replaceAll('\\', '/') ==
            'feature/lib/src/config/{{name}}_api.dart.tmpl';
        final targetRel = _convertTemplatePathToTargetPath(rel);
        list.add(
          TemplateFile(
            relativePath: targetRel,
            content: entity.readAsStringSync(),
            seedOnly: isSeed,
            noSeedOnly: isNoSeedOnly,
            apiOnly: isApiOnly,
          ),
        );
      }
    }
    return list;
  }

  static String _convertTemplatePathToTargetPath(String templateRelPath) {
    var path = templateRelPath.replaceAll('\\', '/');
    if (path.endsWith('.tmpl')) {
      path = path.substring(0, path.length - 5);
    }
    // Map _seed variants back to the primary file path
    if (path == 'feature/lib/{{name}}_seed.dart') {
      path = 'feature/lib/{{name}}.dart';
    } else if (path == 'demo/lib/{{name}}_demo_module_seed.dart') {
      path = 'demo/lib/{{name}}_demo_module.dart';
    }

    if (path.startsWith('feature/')) {
      return 'packages/features/{{name}}/${path.substring(8)}';
    }
    if (path.startsWith('demo/')) {
      final sub = path.substring(5);
      if (sub.startsWith('fixtures/')) {
        return 'packages/dev/demo_mode/fixtures/json/{{name}}/${sub.substring(9)}';
      }
      if (sub.startsWith('lib/')) {
        return 'packages/dev/demo_mode/lib/src/modules/{{name}}/${sub.substring(4)}';
      }
      if (sub.startsWith('test/')) {
        return 'packages/dev/demo_mode/test/handlers/${sub.substring(5)}';
      }
    }
    return path;
  }
}
