import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as p;

typedef IconLookup = Set<String>? Function(String repoRoot);

class SolarIconValidator {
  /// Validates [iconName]. If invalid and icons are available, throws [ArgumentError]
  /// with the closest match suggestion. If icons cannot be loaded, prints a warning to stderr.
  static void validate(
    String iconName, {
    required String repoRoot,
    IconLookup? iconLookup,
  }) {
    final validIcons = (iconLookup ?? loadValidIcons)(repoRoot);
    if (validIcons == null || validIcons.isEmpty) {
      stderr.writeln(
        'Warning: Could not inspect solar_iconkit in .dart_tool/package_config.json; '
        'accepting icon "$iconName" without validation.',
      );
      return;
    }

    if (validIcons.contains(iconName)) {
      return;
    }

    final closest = findClosest(iconName, validIcons);
    throw ArgumentError(
      'Unknown icon "$iconName" in SolarIcons. Did you mean "$closest"?',
    );
  }

  /// Finds and scans solar_iconkit declarations using package_config.json found at or near [repoRoot].
  /// Returns null if package or declarations cannot be found.
  static Set<String>? loadValidIcons(String repoRoot) {
    final configs = _findPackageConfigFiles(repoRoot);
    for (final configFile in configs) {
      final icons = _scanIconsFromConfig(configFile);
      if (icons != null && icons.isNotEmpty) {
        return icons;
      }
    }
    return null;
  }

  static List<File> _findPackageConfigFiles(String repoRoot) {
    final candidateConfigs = <File>[];

    void addCandidate(String dirPath) {
      final f = File(p.join(dirPath, '.dart_tool', 'package_config.json'));
      if (f.existsSync() && !candidateConfigs.any((c) => c.path == f.path)) {
        candidateConfigs.add(f);
      }
    }

    addCandidate(repoRoot);
    addCandidate(p.join(repoRoot, 'apps', 'main_app'));
    addCandidate(p.join(repoRoot, 'packages', 'core', 'core_ui'));

    _scanDirForPackageConfigs(
        Directory(p.join(repoRoot, 'apps')), candidateConfigs);
    _scanDirForPackageConfigs(
        Directory(p.join(repoRoot, 'packages')), candidateConfigs);

    return candidateConfigs;
  }

  static void _scanDirForPackageConfigs(
      Directory dir, List<File> candidateConfigs) {
    if (!dir.existsSync()) return;
    try {
      for (final entity in dir.listSync(recursive: true)) {
        if (entity is Directory && p.basename(entity.path) == '.dart_tool') {
          final f = File(p.join(entity.path, 'package_config.json'));
          if (f.existsSync() &&
              !candidateConfigs.any((c) => c.path == f.path)) {
            candidateConfigs.add(f);
          }
        }
      }
    } catch (_) {}
  }

  static Set<String>? _scanIconsFromConfig(File configFile) {
    try {
      final json =
          jsonDecode(configFile.readAsStringSync()) as Map<String, dynamic>;
      final packages = json['packages'] as List<dynamic>?;
      if (packages == null) return null;

      String? rootUri;
      String packageUri = 'lib/';
      for (final pkg in packages) {
        if (pkg is Map && pkg['name'] == 'solar_iconkit') {
          rootUri = pkg['rootUri'] as String?;
          packageUri = (pkg['packageUri'] as String?) ?? 'lib/';
          break;
        }
      }

      if (rootUri == null) return null;

      String packagePath;
      if (rootUri.startsWith('file://')) {
        packagePath = Uri.parse(rootUri).toFilePath();
      } else {
        packagePath = p.normalize(p.join(p.dirname(configFile.path), rootUri));
      }

      final libDir = Directory(p.join(packagePath, packageUri));
      if (!libDir.existsSync()) return null;

      return _scanDeclarationsInDir(libDir);
    } catch (_) {
      return null;
    }
  }

  static Set<String> _scanDeclarationsInDir(Directory dir) {
    final icons = <String>{};
    final pattern = RegExp(r'static\s+const\s+String\s+([a-zA-Z0-9_]+)\s*=');

    for (final entity in dir.listSync(recursive: true)) {
      if (entity is File && entity.path.endsWith('.dart')) {
        final content = entity.readAsStringSync();
        for (final match in pattern.allMatches(content)) {
          icons.add(match.group(1)!);
        }
      }
    }
    return icons;
  }

  static String findClosest(String target, Iterable<String> candidates) {
    if (candidates.isEmpty) return target;
    String best = candidates.first;
    int minDistance = 999999;
    for (final candidate in candidates) {
      final dist = levenshtein(target.toLowerCase(), candidate.toLowerCase());
      if (dist < minDistance) {
        minDistance = dist;
        best = candidate;
      }
    }
    return best;
  }

  static int levenshtein(String s, String t) {
    if (s == t) return 0;
    if (s.isEmpty) return t.length;
    if (t.isEmpty) return s.length;

    List<int> v0 = List<int>.generate(t.length + 1, (i) => i);
    List<int> v1 = List<int>.filled(t.length + 1, 0);

    for (int i = 0; i < s.length; i++) {
      v1[0] = i + 1;
      for (int j = 0; j < t.length; j++) {
        final cost = (s.codeUnitAt(i) == t.codeUnitAt(j)) ? 0 : 1;
        v1[j + 1] = [
          v1[j] + 1,
          v0[j + 1] + 1,
          v0[j] + cost,
        ].reduce((a, b) => a < b ? a : b);
      }
      for (int j = 0; j <= t.length; j++) {
        v0[j] = v1[j];
      }
    }
    return v0[t.length];
  }
}
