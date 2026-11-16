import 'package:test/test.dart';

import 'helpers/mock_prompter.dart';
import 'helpers/test_repo.dart';

void main() {
  late TestRepo repo;

  setUp(() {
    repo = TestRepo.create();
  });

  tearDown(() {
    repo.dispose();
  });

  group('Step E.2: Flag validation before prompts are shown', () {
    test('bad color flag fails before prompter is called', () {
      final prompter = MockPrompter(hasTerminal: true);
      final scaffolder = repo.createScaffolder(prompter: prompter);

      final result = scaffolder.add('orders', color: 'INVALID_HEX');

      expect(result.success, isFalse);
      expect(result.message, contains('Invalid color hex "INVALID_HEX"'));
      expect(prompter.promptsAsked, isEmpty);
      expect(repo.dirExists('packages/features/orders'), isFalse);
    });

    test('bad icon flag fails before prompter is called', () {
      final prompter = MockPrompter(hasTerminal: true);
      final scaffolder = repo.createScaffolder(
        prompter: prompter,
        iconLookup: (_) => {'widget2', 'box', 'user'},
      );

      final result = scaffolder.add('orders', icon: 'boxx');

      expect(result.success, isFalse);
      expect(result.message, contains('Unknown icon "boxx"'));
      expect(result.message, contains('Did you mean "box"?'));
      expect(prompter.promptsAsked, isEmpty);
      expect(repo.dirExists('packages/features/orders'), isFalse);
    });

    test('unknown flavor in api-url fails before prompter is called', () {
      final prompter = MockPrompter(hasTerminal: true);
      final scaffolder = repo.createScaffolder(prompter: prompter);

      final result = scaffolder.add(
        'orders',
        title: 'Orders',
        apiUrls: {'staging': 'https://staging.example.com'},
      );

      expect(result.success, isFalse);
      expect(result.message, contains('Unknown flavor "staging"'));
      expect(prompter.promptsAsked, isEmpty);
      expect(repo.dirExists('packages/features/orders'), isFalse);
    });

    test('production URL without https fails before prompter is called', () {
      final prompter = MockPrompter(hasTerminal: true);
      final scaffolder = repo.createScaffolder(prompter: prompter);

      final result = scaffolder.add(
        'orders',
        title: 'Orders',
        apiUrls: {'production': 'http://insecure.example.com'},
      );

      expect(result.success, isFalse);
      expect(result.message, contains('Production URL must use https'));
      expect(prompter.promptsAsked, isEmpty);
      expect(repo.dirExists('packages/features/orders'), isFalse);
    });

    test('api options when apiHost is false fail before prompter is called',
        () {
      final prompter = MockPrompter(hasTerminal: true);
      final scaffolder = repo.createScaffolder(prompter: prompter);

      final result = scaffolder.add(
        'orders',
        title: 'Orders',
        apiHost: false,
        apiAuth: 'session',
      );

      expect(result.success, isFalse);
      expect(result.message,
          contains('Cannot specify API options when api-host is false'));
      expect(prompter.promptsAsked, isEmpty);
      expect(repo.dirExists('packages/features/orders'), isFalse);
    });

    test('invalid api-auth fails before prompter is called', () {
      final prompter = MockPrompter(hasTerminal: true);
      final scaffolder = repo.createScaffolder(prompter: prompter);

      final result = scaffolder.add(
        'orders',
        title: 'Orders',
        apiHost: true,
        apiAuth: 'bearer',
      );

      expect(result.success, isFalse);
      expect(result.message, contains('Invalid --api-auth "bearer"'));
      expect(prompter.promptsAsked, isEmpty);
      expect(repo.dirExists('packages/features/orders'), isFalse);
    });

    test('api-token-define with session auth fails before prompter is called',
        () {
      final prompter = MockPrompter(hasTerminal: true);
      final scaffolder = repo.createScaffolder(prompter: prompter);

      final result = scaffolder.add(
        'orders',
        title: 'Orders',
        apiHost: true,
        apiAuth: 'session',
        apiTokenDefine: 'CUSTOM_TOKEN',
      );

      expect(result.success, isFalse);
      expect(
          result.message,
          contains(
              'Option --api-token-define is only allowed for static auth'));
      expect(prompter.promptsAsked, isEmpty);
      expect(repo.dirExists('packages/features/orders'), isFalse);
    });

    test('invalid token define format fails before prompter is called', () {
      final prompter = MockPrompter(hasTerminal: true);
      final scaffolder = repo.createScaffolder(prompter: prompter);

      final result = scaffolder.add(
        'orders',
        title: 'Orders',
        apiHost: true,
        apiAuth: 'static',
        apiTokenDefine: 'invalid-name',
      );

      expect(result.success, isFalse);
      expect(
          result.message, contains('Invalid token define name "invalid-name"'));
      expect(prompter.promptsAsked, isEmpty);
      expect(repo.dirExists('packages/features/orders'), isFalse);
    });

    test('api-header with auth none fails before prompter is called', () {
      final prompter = MockPrompter(hasTerminal: true);
      final scaffolder = repo.createScaffolder(prompter: prompter);

      final result = scaffolder.add(
        'orders',
        title: 'Orders',
        apiHost: true,
        apiAuth: 'none',
        apiHeader: 'X-Custom-Key',
      );

      expect(result.success, isFalse);
      expect(result.message,
          contains('Option --api-header is not allowed for auth none'));
      expect(prompter.promptsAsked, isEmpty);
      expect(repo.dirExists('packages/features/orders'), isFalse);
    });
  });

  group('Step E.3: Partial --api-url skips prompts for remaining flavors', () {
    test('when one --api-url is given, does not ask for remaining flavors', () {
      final prompter = MockPrompter(
        answers: [
          'none', // Auth
        ],
        hasTerminal: true,
      );
      final scaffolder = repo.createScaffolder(prompter: prompter);

      final result = scaffolder.add(
        'orders',
        title: 'Orders',
        apiUrls: {'development': 'https://dev.example.com'},
      );

      expect(result.success, isTrue);
      expect(
        prompter.promptsAsked.any((p) => p.contains('URL for production')),
        isFalse,
      );

      final apiFile = repo
          .readFile('packages/features/orders/lib/src/config/orders_api.dart');
      expect(
          apiFile, contains("Flavor.development: 'https://dev.example.com'"));
      expect(apiFile, isNot(contains('Flavor.production')));
    });
  });
}
