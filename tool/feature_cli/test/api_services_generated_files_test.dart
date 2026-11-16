import 'package:feature_cli/feature_cli.dart';
import 'package:test/test.dart';

import 'helpers/mock_prompter.dart';
import 'helpers/test_repo.dart';

void main() {
  late TestRepo repo;
  late FeatureScaffolder scaffolder;
  setUp(() {
    repo = TestRepo.create();
    final testIcons = {
      'widget2',
      'box',
      'lockPassword',
      'user',
      'home2',
      'bell',
      'gps',
      'camera',
    };
    scaffolder = repo.createScaffolder(iconLookup: (_) => testIcons);
  });
  tearDown(() {
    repo.dispose();
  });
  group('API services configuration', () {
    test('interactive mode: does not ask fields already provided by flags', () {
      final prompter = MockPrompter(
        answers: [
          'session', // asks auth
        ],
      );
      final result = scaffolder.add(
        'reports',
        title: 'Reports',
        apiHost: true,
        apiUrls: {'development': 'https://dev.example.com'},
        prompter: prompter,
      );
      expect(result.success, isTrue);
      expect(prompter.promptsAsked,
          isNot(contains(contains('Separate API host'))));
      expect(prompter.promptsAsked,
          isNot(contains(contains('URL for development'))));
      expect(prompter.promptsAsked, isNot(contains(contains('URL for'))));
    });
    test('generated files for session auth', () {
      final result = scaffolder.add(
        'reports',
        title: 'Reports',
        apiUrls: {'development': 'https://reports-dev.example.com'},
        apiAuth: 'session',
      );
      expect(result.success, isTrue);

      final apiFile = repo.readFile(
          'packages/features/reports/lib/src/config/reports_api.dart');
      expect(apiFile, contains("const reportsApi = ApiServiceSpec("));
      expect(
          apiFile,
          contains(
              "baseUrlOverride: String.fromEnvironment('REPORTS_BASE_URL')"));
      expect(apiFile, contains('auth: ApiAuthSpec.session()'));

      final moduleFile = repo
          .readFile('packages/features/reports/lib/src/reports_module.dart');
      expect(moduleFile,
          contains("import 'package:reports/src/config/reports_api.dart';"));
      expect(
          moduleFile,
          contains(
              '@override\n  List<ApiServiceSpec> get apiServices => const [reportsApi];'));

      final datasourceFile = repo.readFile(
          'packages/features/reports/lib/src/data/datasources/reports_remote_datasource.dart');
      expect(
          datasourceFile,
          contains(
              "ReportsRemoteDataSourceImpl(@Named('reports') this._api);"));
    });
    test('generated files for static auth with header and prefix', () {
      final result = scaffolder.add(
        'reports',
        title: 'Reports',
        apiUrls: {'development': 'https://reports-dev.example.com'},
        apiAuth: 'static',
        apiTokenDefine: 'REPORTS_SECRET_KEY',
        apiHeader: 'X-Reports-Token',
        apiPrefix: 'Token',
      );
      expect(result.success, isTrue);

      final apiFile = repo.readFile(
          'packages/features/reports/lib/src/config/reports_api.dart');
      expect(
        apiFile,
        contains(
            "auth: ApiAuthSpec.staticToken(token: String.fromEnvironment('REPORTS_SECRET_KEY'), headerName: 'X-Reports-Token', prefix: 'Token')"),
      );
    });
    test('generated files for none auth', () {
      final result = scaffolder.add(
        'reports',
        title: 'Reports',
        apiUrls: {'development': 'https://reports-dev.example.com'},
        apiAuth: 'none',
      );
      expect(result.success, isTrue);

      final apiFile = repo.readFile(
          'packages/features/reports/lib/src/config/reports_api.dart');
      expect(apiFile, contains('auth: ApiAuthSpec.none()'));
    });
    test('feature without API host produces exact same output as before', () {
      final result = scaffolder.add('reports', title: 'Reports');
      expect(result.success, isTrue);

      expect(
          repo.fileExists(
              'packages/features/reports/lib/src/config/reports_api.dart'),
          isFalse);

      final moduleFile = repo
          .readFile('packages/features/reports/lib/src/reports_module.dart');
      expect(moduleFile, isNot(contains('reports_api.dart')));
      expect(moduleFile, isNot(contains('apiServices')));

      final datasourceFile = repo.readFile(
          'packages/features/reports/lib/src/data/datasources/reports_remote_datasource.dart');
      expect(
          datasourceFile, contains('ReportsRemoteDataSourceImpl(this._api);'));
    });
    test(
        'add with dedicated API host then remove restores the entire tree byte-by-byte',
        () {
      final initialSnapshot = repo.takeSnapshot();

      final addResult = scaffolder.add(
        'reports',
        title: 'Reports',
        apiUrls: {
          'development': 'https://reports-dev.example.com',
          'production': 'https://reports.example.com',
        },
        apiAuth: 'static',
        apiTokenDefine: 'REPORTS_API_TOKEN',
        apiHeader: 'X-Reports-Token',
        apiPrefix: 'Token',
      );
      expect(addResult.success, isTrue);
      expect(
          repo.fileExists(
              'packages/features/reports/lib/src/config/reports_api.dart'),
          isTrue);

      final removeResult = scaffolder.remove('reports');
      expect(removeResult.success, isTrue);

      final finalSnapshot = repo.takeSnapshot();
      expect(finalSnapshot.keys.toSet(), equals(initialSnapshot.keys.toSet()));

      for (final path in initialSnapshot.keys) {
        expect(
          finalSnapshot[path],
          equals(initialSnapshot[path]),
          reason:
              'File $path changed after round-trip add/remove with API host',
        );
      }
    });
  });
}
