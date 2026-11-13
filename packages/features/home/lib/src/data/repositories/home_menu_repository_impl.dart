import 'package:core_api/core_api.dart';
import 'package:core_config/core_config.dart';
import 'package:home/src/data/datasources/home_menu_datasource.dart';
import 'package:home/src/data/models/feature_permission_model.dart';
import 'package:home/src/domain/entities/home_menu_result.dart';
import 'package:home/src/domain/entities/resolved_feature_menu_entity.dart';
import 'package:home/src/domain/repositories/home_menu_repository.dart';
import 'package:injectable/injectable.dart';

/// Intersects backend module permissions against [FeatureMenuRegistry] with
/// respect to each entry's [MenuAccess] policy.
@LazySingleton(as: HomeMenuRepository)
class HomeMenuRepositoryImpl implements HomeMenuRepository {
  const HomeMenuRepositoryImpl(this._dataSource, this._registry);

  final HomeMenuDataSource _dataSource;
  final FeatureMenuRegistry _registry;

  @override
  Future<Either<Failure, HomeMenuResult>> getVisibleMenus() async {
    final hasPermissionEntries =
        _registry.entries.any((e) => e.access == MenuAccess.permission);

    // If no compiled modules require permission check, bypass backend call completely.
    if (!hasPermissionEntries) {
      final resolved = _registry.entries
          .where((e) => e.access == MenuAccess.public)
          .map((e) => ResolvedFeatureMenuEntity(entry: e, order: e.order))
          .toList()
        ..sort((a, b) => a.order.compareTo(b.order));
      return Right(
        HomeMenuResult(menus: resolved, permissionsUnavailable: false),
      );
    }

    try {
      final permissions = await _dataSource.getModulePermissions();
      final permissionsByCode = <String, FeaturePermissionModel>{};
      for (final p in permissions) {
        permissionsByCode.putIfAbsent(p.normalizedCode, () => p);
      }

      final resolved = <ResolvedFeatureMenuEntity>[];

      for (final entry in _registry.entries) {
        final permission = permissionsByCode[entry.normalizedId];
        final bool isVisible;
        final int resolvedOrder;

        if (entry.access == MenuAccess.public) {
          if (permission == null) {
            isVisible = true;
            resolvedOrder = entry.order;
          } else if (permission.enabled) {
            isVisible = true;
            resolvedOrder = permission.order ?? entry.order;
          } else {
            isVisible = false;
            resolvedOrder = entry.order;
          }
        } else {
          // MenuAccess.permission
          if (permission != null && permission.enabled) {
            isVisible = true;
            resolvedOrder = permission.order ?? entry.order;
          } else {
            isVisible = false;
            resolvedOrder = entry.order;
          }
        }

        if (isVisible) {
          resolved.add(
            ResolvedFeatureMenuEntity(
              entry: entry,
              order: resolvedOrder,
            ),
          );
        }
      }

      resolved.sort((a, b) => a.order.compareTo(b.order));
      return Right(
        HomeMenuResult(menus: resolved, permissionsUnavailable: false),
      );
    } catch (e) {
      final publicEntries =
          _registry.entries.where((e) => e.access == MenuAccess.public).toList();

      if (publicEntries.isEmpty) {
        return ErrorHandler.handle(e);
      }

      final resolved = publicEntries
          .map((e) => ResolvedFeatureMenuEntity(entry: e, order: e.order))
          .toList()
        ..sort((a, b) => a.order.compareTo(b.order));

      return Right(
        HomeMenuResult(
          menus: resolved,
          permissionsUnavailable: true,
        ),
      );
    }
  }
}
