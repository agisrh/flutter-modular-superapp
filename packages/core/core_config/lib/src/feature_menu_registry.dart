import 'package:core_config/src/feature_menu_entry.dart';
import 'package:core_config/src/feature_module.dart';

/// Registry of all [FeatureMenuEntry] instances compiled and active in `main_app`.
///
/// Consumed by the Home feature so it can intersect installed Flutter modules
/// with backend-granted user permissions without importing other feature packages.
class FeatureMenuRegistry {
  FeatureMenuRegistry(List<FeatureMenuEntry> entries)
      : _entries = List.unmodifiable(entries),
        _byId = {
          for (final entry in entries) entry.normalizedId: entry,
        };

  factory FeatureMenuRegistry.fromModules(Iterable<FeatureModule> modules) {
    final entries = <FeatureMenuEntry>[];
    final moduleById = <String, FeatureModule>{};

    for (final module in modules) {
      final entry = module.menuEntry;
      if (entry != null) {
        final id = entry.normalizedId;
        final existing = moduleById[id];
        if (existing != null) {
          throw StateError(
            'Duplicate menu entry id "$id" found in ${existing.runtimeType} and ${module.runtimeType}.',
          );
        }
        moduleById[id] = module;
        entries.add(entry);
      }
    }

    return FeatureMenuRegistry(entries);
  }

  final List<FeatureMenuEntry> _entries;
  final Map<String, FeatureMenuEntry> _byId;

  List<FeatureMenuEntry> get entries => _entries;

  FeatureMenuEntry? findById(String id) => _byId[id.trim().toLowerCase()];

  bool contains(String id) => _byId.containsKey(id.trim().toLowerCase());
}
