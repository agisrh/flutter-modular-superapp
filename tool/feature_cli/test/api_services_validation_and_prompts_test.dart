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
    test('--api-url repeatable populates multiple flavors', () {
      final result = scaffolder.add(
        'reports',
        title: 'Reports',
        apiUrls: {
          'development': 'https://reports-dev.example.com',
          'production': 'https://reports.example.com',
        },
        apiAuth: 'session',
      );
      expect(result.success, isTrue);
      final apiFile = repo.readFile(
          'packages/features/reports/lib/src/config/reports_api.dart');
      expect(apiFile,
          contains("Flavor.development: 'https://reports-dev.example.com'"));
      expect(apiFile,
          contains("Flavor.production: 'https://reports.example.com'"));
    });
    test('rejects unknown flavor with valid flavor list', () {
      final result = scaffolder.add(
        'reports',
        title: 'Reports',
        apiUrls: {'qa': 'https://reports-qa.example.com'},
        apiAuth: 'session',
      );
      expect(result.success, isFalse);
      expect(result.message, contains('qa'));
      expect(result.message, contains('Valid flavors'));
    });
    test('rejects invalid URL format', () {
      final result = scaffolder.add(
        'reports',
        title: 'Reports',
        apiUrls: {'development': 'not-a-valid-url'},
        apiAuth: 'session',
      );
      expect(result.success, isFalse);
      expect(result.message, contains('Invalid URL'));
    });
    test('rejects non-https URL for production flavor', () {
      final result = scaffolder.add(
        'reports',
        title: 'Reports',
        apiUrls: {'production': 'http://reports.example.com'},
        apiAuth: 'session',
      );
      expect(result.success, isFalse);
      expect(result.message, contains('Production URL must use https'));
    });
    test('requires --api-auth when apiHost is true in non-terminal mode', () {
      final result = scaffolder.add(
        'reports',
        title: 'Reports',
        apiHost: true,
        prompter: MockPrompter(hasTerminal: false),
      );
      expect(result.success, isFalse);
      expect(result.message, contains('--api-auth'));
    });
    test('rejects --api-token-define on auth none and session', () {
      final noneResult = scaffolder.add(
        'reports_none',
        title: 'Reports',
        apiAuth: 'none',
        apiTokenDefine: 'REPORTS_TOKEN',
      );
      expect(noneResult.success, isFalse);
      expect(
          noneResult.message,
          contains(
              'Option --api-token-define is only allowed for static auth'));

      final sessionResult = scaffolder.add(
        'reports_session',
        title: 'Reports',
        apiAuth: 'session',
        apiTokenDefine: 'REPORTS_TOKEN',
      );
      expect(sessionResult.success, isFalse);
      expect(
          sessionResult.message,
          contains(
              'Option --api-token-define is only allowed for static auth'));
    });
    test('rejects --api-header and --api-prefix on auth none', () {
      final headerResult = scaffolder.add(
        'reports_hdr',
        title: 'Reports',
        apiAuth: 'none',
        apiHeader: 'X-Token',
      );
      expect(headerResult.success, isFalse);
      expect(headerResult.message,
          contains('Option --api-header is not allowed for auth none'));

      final prefixResult = scaffolder.add(
        'reports_pfx',
        title: 'Reports',
        apiAuth: 'none',
        apiPrefix: 'Bearer',
      );
      expect(prefixResult.success, isFalse);
      expect(prefixResult.message,
          contains('Option --api-prefix is not allowed for auth none'));
    });
    test('rejects invalid token define name', () {
      final result = scaffolder.add(
        'reports',
        title: 'Reports',
        apiAuth: 'static',
        apiTokenDefine: '123_INVALID',
      );
      expect(result.success, isFalse);
      expect(result.message, contains('Invalid token define name'));
    });
    test('rejects invalid header name', () {
      final result = scaffolder.add(
        'reports',
        title: 'Reports',
        apiAuth: 'session',
        apiHeader: 'Bad Header',
      );
      expect(result.success, isFalse);
      expect(result.message, contains('Invalid header name'));
    });
    test('warns when custom header does not contain sensitive keywords', () {
      final result = scaffolder.add(
        'reports',
        title: 'Reports',
        apiAuth: 'session',
        apiHeader: 'X-Custom-Identifier',
      );
      expect(result.success, isTrue);
      expect(result.message, contains('Warning: header "X-Custom-Identifier"'));
    });
    test('interactive mode: answers yes, partially empty URLs, session auth',
        () {
      final prompter = MockPrompter(
        answers: [
          'Reports Feature', // Menu title
          '', // Subtitle
          '', // Description
          'widget2', // Icon
          '2563EB', // Color
          'permission', // Access
          '10', // Order
          'y', // Separate API host?
          'https://reports-dev.example.com', // development URL
          '', // production URL (empty = fallback)
          'session', // Auth
        ],
      );
      final result = scaffolder.add('reports', prompter: prompter);
      expect(result.success, isTrue);

      final apiFile = repo.readFile(
          'packages/features/reports/lib/src/config/reports_api.dart');
      expect(apiFile,
          contains("Flavor.development: 'https://reports-dev.example.com'"));
      expect(apiFile, isNot(contains('Flavor.production')));
      expect(apiFile, contains('ApiAuthSpec.session()'));
    });
    test('interactive mode: repeats auth prompt when empty or invalid', () {
      final prompter = MockPrompter(
        answers: [
          'y', // Separate API host?
          '', // development URL
          '', // production URL
          '', // empty auth
          'invalid_auth', // invalid auth
          'static', // valid auth
          'REPORTS_CUSTOM_TOKEN', // Token define name
        ],
      );
      final result = scaffolder.add(
        'reports',
        title: 'Reports',
        prompter: prompter,
      );
      expect(result.success, isTrue);

      final apiFile = repo.readFile(
          'packages/features/reports/lib/src/config/reports_api.dart');
      expect(apiFile,
          contains("token: String.fromEnvironment('REPORTS_CUSTOM_TOKEN')"));
    });
    test('interactive mode: EOF during API prompt terminates cleanly', () {
      final prompter = MockPrompter(
        answers: [
          'Reports Feature',
          '',
          '',
          'widget2',
          '2563EB',
          'permission',
          '10',
          // EOF before answering API prompt
        ],
        eof: true,
      );
      final result = scaffolder.add('reports', prompter: prompter);
      expect(result.success, isFalse);
    });
    test('interactive mode: --no-menu still asks API prompts', () {
      final prompter = MockPrompter(
        answers: [
          'y', // Separate API host?
          'https://dev.example.com', // dev
          'https://prod.example.com', // prod
          'none', // Auth
        ],
      );
      final result =
          scaffolder.add('reports', noMenu: true, prompter: prompter);
      expect(result.success, isTrue);

      expect(
          repo.fileExists(
              'packages/features/reports/lib/src/config/reports_api.dart'),
          isTrue);
      final apiFile = repo.readFile(
          'packages/features/reports/lib/src/config/reports_api.dart');
      expect(apiFile, contains('ApiAuthSpec.none()'));
    });
  });
}
