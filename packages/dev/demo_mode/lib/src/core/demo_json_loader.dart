import 'dart:convert';

import 'package:demo_mode/src/core/demo_module.dart';
import 'package:demo_mode/src/demo_modules.dart';

typedef DemoAssetReader = Future<String> Function(String key);

/// Builds a combined map of fixtures from [modules] (or [demoModules] if omitted).
/// Throws a [StateError] if duplicate fixture keys are found across different modules.
Map<String, String> buildFixtureMap([List<DemoModule>? modules]) {
  final targetModules = modules ?? demoModules;
  final owners = <String, String>{};
  final combined = <String, String>{};

  for (final module in targetModules) {
    for (final entry in module.fixtures.entries) {
      final existingOwner = owners[entry.key];
      if (existingOwner != null) {
        throw StateError(
          'Duplicate demo JSON fixture key "${entry.key}" found in modules '
          '"$existingOwner" and "${module.name}".',
        );
      }
      owners[entry.key] = module.name;
      combined[entry.key] = entry.value;
    }
  }

  return combined;
}

/// Registry of all demo JSON fixtures aggregated from [demoModules].
Map<String, String> get demoJsonFixtures => buildFixtureMap();

/// Loads and deep-clones dummy JSON response fixtures per module
/// (`<module>/<scenario>.json`) so in-memory mutations in one mock request never
/// leak across subsequent calls.
class DemoJsonLoader {
  DemoJsonLoader({
    Map<String, String>? fixtures,
    List<DemoModule>? modules,
    DemoAssetReader? assetReader,
  }) : _fixtures = fixtures ??
            (modules != null ? buildFixtureMap(modules) : demoJsonFixtures),
       _assetReader = assetReader;

  final Map<String, String> _fixtures;
  final DemoAssetReader? _assetReader;
  final Map<String, Map<String, dynamic>> _cache = <String, Map<String, dynamic>>{};

  /// Loads fixture `[relativePath]` (e.g. `'auth/login_200.json'`).
  /// Set [stampTimestamp] to false to preserve the raw fixture `meta.timestamp`.
  Future<Map<String, dynamic>> load(
    String relativePath, {
    bool stampTimestamp = true,
  }) async {
    final normalized = relativePath.startsWith('/')
        ? relativePath.substring(1)
        : relativePath;

    var template = _cache[normalized];
    if (template == null) {
      final raw = await _readRaw(normalized);
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        throw FormatException(
          'Demo fixture "$normalized" must decode to a JSON object.',
        );
      }
      template = decoded;
      _cache[normalized] = template;
    }

    final copy = _deepClone(template) as Map<String, dynamic>;
    if (stampTimestamp) {
      final meta = copy['meta'];
      if (meta is Map<String, dynamic>) {
        meta['timestamp'] = DateTime.now().toUtc().toIso8601String();
      }
    }
    return copy;
  }

  Future<String> _readRaw(String normalizedKey) async {
    final reader = _assetReader;
    if (reader != null) {
      return reader(normalizedKey);
    }
    final raw = _fixtures[normalizedKey];
    if (raw == null) {
      throw ArgumentError.value(
        normalizedKey,
        'relativePath',
        'Unknown demo JSON fixture',
      );
    }
    return raw;
  }

  void clearCache() => _cache.clear();

  static Object? _deepClone(Object? value) {
    if (value is Map<String, dynamic>) {
      return <String, dynamic>{
        for (final entry in value.entries) entry.key: _deepClone(entry.value),
      };
    }
    if (value is List) {
      return <Object?>[for (final item in value) _deepClone(item)];
    }
    return value;
  }
}
