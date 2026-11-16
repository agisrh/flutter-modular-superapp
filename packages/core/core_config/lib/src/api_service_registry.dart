import 'api_service_spec.dart';
import 'feature_module.dart';

/// Registry of all [ApiServiceSpec] instances declared across active feature modules.
class ApiServiceRegistry {
  ApiServiceRegistry(List<ApiServiceSpec> specs)
      : _specs = List.unmodifiable(specs),
        _byName = {} {
    for (final spec in specs) {
      final name = spec.name;
      if (!ApiServiceSpec.isValidName(name)) {
        throw ArgumentError.value(
          name,
          'name',
          'API service name "$name" must match ^[a-z][a-z0-9_]*\$.',
        );
      }
      if (_byName.containsKey(name)) {
        throw StateError('Duplicate API service name "$name".');
      }
      _byName[name] = spec;
    }
  }

  factory ApiServiceRegistry.fromModules(Iterable<FeatureModule> modules) {
    final specs = <ApiServiceSpec>[];
    final moduleByName = <String, FeatureModule>{};

    for (final module in modules) {
      for (final spec in module.apiServices) {
        final name = spec.name;
        if (!ApiServiceSpec.isValidName(name)) {
          throw ArgumentError(
            'Invalid API service name "$name" in ${module.runtimeType}. Name must match ^[a-z][a-z0-9_]*\$.',
          );
        }
        final existing = moduleByName[name];
        if (existing != null) {
          throw StateError(
            'Duplicate API service name "$name" found in ${existing.runtimeType} and ${module.runtimeType}.',
          );
        }
        moduleByName[name] = module;
        specs.add(spec);
      }
    }

    return ApiServiceRegistry(specs);
  }

  final List<ApiServiceSpec> _specs;
  final Map<String, ApiServiceSpec> _byName;

  List<ApiServiceSpec> get specs => _specs;

  ApiServiceSpec? findByName(String name) => _byName[name.trim().toLowerCase()];

  bool contains(String name) => _byName.containsKey(name.trim().toLowerCase());
}
