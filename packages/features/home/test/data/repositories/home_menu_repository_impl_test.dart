import 'package:core_api/core_api.dart';
import 'package:core_config/core_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home/src/data/datasources/home_menu_datasource.dart';
import 'package:home/src/data/models/feature_permission_model.dart';
import 'package:home/src/data/repositories/home_menu_repository_impl.dart';

class _TrackingHomeMenuDataSource implements HomeMenuDataSource {
  _TrackingHomeMenuDataSource(this._permissions);

  final List<FeaturePermissionModel> _permissions;
  int callCount = 0;

  @override
  Future<List<FeaturePermissionModel>> getModulePermissions() async {
    callCount++;
    return _permissions;
  }
}

class _FailingHomeMenuDataSource implements HomeMenuDataSource {
  const _FailingHomeMenuDataSource(this._error);

  final Object _error;

  @override
  Future<List<FeaturePermissionModel>> getModulePermissions() async {
    throw _error;
  }
}

FeatureMenuEntry _entry(String id,
    {int order = 0, MenuAccess access = MenuAccess.permission}) {
  return FeatureMenuEntry(
    id: id,
    routePath: '/$id',
    icon: 'box',
    color: const Color(0xFF2563EB),
    order: order,
    access: access,
    titleBuilder: (_) => id,
    subtitleBuilder: (_) => id,
    descriptionBuilder: (_) => id,
  );
}

void main() {
  group('FeaturePermissionModel', () {
    test('parses items from standardized Spring Boot data.items envelope', () {
      final parsed = FeaturePermissionModel.listFromResponseJson({
        'success': true,
        'code': 'OK',
        'message': 'Module list loaded.',
        'data': {
          'items': [
            {
              'code': 'orders',
              'enabled': true,
              'order': 1,
              'permissions': ['READ', 'CREATE'],
            },
            {
              'code': 'gate_check',
              'enabled': false,
              'order': 2,
              'permissions': <String>[]
            },
          ],
        },
      });

      expect(parsed.length, 2);
      expect(parsed.first.code, 'orders');
      expect(parsed.first.enabled, isTrue);
      expect(parsed.first.order, 1);
      expect(parsed.last.enabled, isFalse);
    });
  });

  group('HomeMenuRepositoryImpl', () {
    test(
        'bypasses API call completely when registry has no permission-gated entries',
        () async {
      final dataSource = _TrackingHomeMenuDataSource([]);
      final registry = FeatureMenuRegistry([
        _entry('public_1', order: 10, access: MenuAccess.public),
        _entry('public_2', order: 5, access: MenuAccess.public),
      ]);

      final repository = HomeMenuRepositoryImpl(dataSource, registry);
      final result = await repository.getVisibleMenus();

      expect(dataSource.callCount, 0); // Verified never called
      result.fold((failure) => fail('Expected Right, got Left($failure)'),
          (menuResult) {
        expect(menuResult.permissionsUnavailable, isFalse);
        expect(menuResult.menus.map((m) => m.entry.id).toList(),
            ['public_2', 'public_1']);
      });
    });

    test('implements full policy table for public and permission entries',
        () async {
      // 1. pub_unmentioned: public + backend does not mention -> visible
      // 2. pub_enabled: public + backend enabled: true -> visible
      // 3. pub_disabled: public + backend enabled: false -> hidden
      // 4. perm_unmentioned: permission + backend does not mention -> hidden
      // 5. perm_enabled: permission + backend enabled: true -> visible
      // 6. perm_disabled: permission + backend enabled: false -> hidden
      final dataSource = _TrackingHomeMenuDataSource([
        const FeaturePermissionModel(
            code: 'pub_enabled', enabled: true, order: 2),
        const FeaturePermissionModel(
            code: 'pub_disabled', enabled: false, order: 3),
        const FeaturePermissionModel(
            code: 'perm_enabled', enabled: true, order: 4),
        const FeaturePermissionModel(
            code: 'perm_disabled', enabled: false, order: 5),
      ]);

      final registry = FeatureMenuRegistry([
        _entry('pub_unmentioned', order: 1, access: MenuAccess.public),
        _entry('pub_enabled', order: 10, access: MenuAccess.public),
        _entry('pub_disabled', order: 11, access: MenuAccess.public),
        _entry('perm_unmentioned', order: 12, access: MenuAccess.permission),
        _entry('perm_enabled', order: 13, access: MenuAccess.permission),
        _entry('perm_disabled', order: 14, access: MenuAccess.permission),
      ]);

      final repository = HomeMenuRepositoryImpl(dataSource, registry);
      final result = await repository.getVisibleMenus();

      expect(dataSource.callCount, 1);
      result.fold((failure) => fail('Expected Right, got Left($failure)'),
          (menuResult) {
        expect(menuResult.permissionsUnavailable, isFalse);
        final visibleIds = menuResult.menus.map((m) => m.entry.id).toList();
        expect(visibleIds, ['pub_unmentioned', 'pub_enabled', 'perm_enabled']);
        expect(menuResult.menus.map((m) => m.order).toList(), [1, 2, 4]);
      });
    });

    test('backend order overrides entry.order and normalizes case/whitespace',
        () async {
      final dataSource = _TrackingHomeMenuDataSource([
        const FeaturePermissionModel(code: ' ORDERS ', enabled: true, order: 1),
        const FeaturePermissionModel(code: 'reports', enabled: true, order: 5),
      ]);
      final registry = FeatureMenuRegistry([
        _entry('orders', order: 10, access: MenuAccess.permission),
        _entry('reports', order: 2, access: MenuAccess.permission),
      ]);

      final repository = HomeMenuRepositoryImpl(dataSource, registry);
      final result = await repository.getVisibleMenus();

      result.fold((failure) => fail('Expected Right, got Left($failure)'),
          (menuResult) {
        expect(menuResult.menus.map((m) => m.entry.id).toList(),
            ['orders', 'reports']);
        expect(menuResult.menus.map((m) => m.order).toList(), [1, 5]);
      });
    });

    test(
      'API failure with public entries returns Right with permissionsUnavailable true',
      () async {
        final dataSource = _FailingHomeMenuDataSource(
          ServerResponseException(
            statusCode: 500,
            message: 'HTTP 500',
            data: const {
              'success': false,
              'code': 'SERVICE_UNAVAILABLE',
              'message': 'Down'
            },
          ),
        );
        final registry = FeatureMenuRegistry([
          _entry('public_app', order: 1, access: MenuAccess.public),
          _entry('permission_app', order: 2, access: MenuAccess.permission),
        ]);

        final repository = HomeMenuRepositoryImpl(dataSource, registry);
        final result = await repository.getVisibleMenus();

        result.fold(
          (failure) => fail(
              'Expected Right with fallback public modules, got Left($failure)'),
          (menuResult) {
            expect(menuResult.permissionsUnavailable, isTrue);
            expect(menuResult.menus.map((m) => m.entry.id).toList(),
                ['public_app']);
          },
        );
      },
    );

    test('API failure without public entries returns Left(ServerFailure)',
        () async {
      final dataSource = _FailingHomeMenuDataSource(
        ServerResponseException(
          statusCode: 500,
          message: 'HTTP 500',
          data: const {
            'success': false,
            'code': 'MODULE_SERVICE_UNAVAILABLE',
            'message': 'Failed to load the module list.',
          },
        ),
      );
      final registry = FeatureMenuRegistry([
        _entry('permission_app', order: 1, access: MenuAccess.permission),
      ]);

      final repository = HomeMenuRepositoryImpl(dataSource, registry);
      final result = await repository.getVisibleMenus();

      result.fold((failure) {
        expect(failure, isA<ServerFailure>());
        expect(failure.statusCode, 500);
        expect(failure.errorCode, 'MODULE_SERVICE_UNAVAILABLE');
        expect(failure.message, 'Failed to load the module list.');
      }, (_) => fail('Expected Left(ServerFailure)'));
    });
  });
}
