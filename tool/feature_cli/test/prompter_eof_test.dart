import 'package:feature_cli/feature_cli.dart';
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

  group('Step E.1: EOF on prompts with and without defaults', () {
    test('EOF on prompt with default value returns the default value', () {
      final prompter = MockPrompter(eof: true, eofReturnsDefault: true);
      final result = prompter.prompt(
        'Use separate API host?',
        defaultValue: 'N',
        required: false,
      );
      expect(result, equals('N'));
    });

    test('EOF on required prompt throws PrompterEofException naming prompt',
        () {
      final prompter = MockPrompter(eof: true, eofReturnsDefault: true);
      expect(
        () => prompter.prompt('Menu title', required: true),
        throwsA(
          isA<PrompterEofException>().having(
            (e) => e.message,
            'message',
            equals(
              'Input ended while asking for "Menu title". Provide it with a flag (for example --title) or use --no-menu.',
            ),
          ),
        ),
      );
    });

    test(
        'EOF on required API auth prompt throws PrompterEofException naming prompt',
        () {
      final prompter = MockPrompter(eof: true, eofReturnsDefault: true);
      expect(
        () => prompter.prompt('Auth (session/static/none)', required: true),
        throwsA(
          isA<PrompterEofException>().having(
            (e) => e.message,
            'message',
            equals(
              'Input ended while asking for "Auth (session/static/none)". Provide it with a flag (for example --title) or use --no-menu.',
            ),
          ),
        ),
      );
    });

    test(
        'Scaffolder add with EOF on required prompt aborts cleanly with named message',
        () {
      final scaffolder = repo.createScaffolder(
        prompter: MockPrompter(eof: true, eofReturnsDefault: true),
      );
      final result = scaffolder.add('orders');

      expect(result.success, isFalse);
      expect(
        result.message,
        equals(
          'Input ended while asking for "Menu title". Provide it with a flag (for example --title) or use --no-menu.',
        ),
      );
      expect(repo.dirExists('packages/features/orders'), isFalse);
    });

    test(
        'Scaffolder add with EOF on prompt with default takes default and succeeds',
        () {
      // --title is provided, so menu prompts are skipped.
      // Next prompt is 'Use a separate API host for this feature? (y/N)' with default 'N'.
      // On EOF, it takes default 'N' and succeeds.
      final scaffolder = repo.createScaffolder(
        prompter: MockPrompter(eof: true, eofReturnsDefault: true),
      );
      final result = scaffolder.add('orders', title: 'Orders');

      expect(result.success, isTrue);
      expect(repo.dirExists('packages/features/orders'), isTrue);
      // Since it took 'N', no dedicated API service was generated.
      expect(
        repo.fileExists(
            'packages/features/orders/lib/src/config/orders_api.dart'),
        isFalse,
      );
    });

    test(
        'Scaffolder add with static auth takes default token define name on EOF',
        () {
      final prompter = MockPrompter(eof: true, eofReturnsDefault: true);
      final scaffolder = repo.createScaffolder(prompter: prompter);
      final result = scaffolder.add(
        'orders',
        title: 'Orders',
        apiHost: true,
        apiAuth: 'static',
      );

      expect(result.success, isTrue);
      final apiFile = repo
          .readFile('packages/features/orders/lib/src/config/orders_api.dart');
      expect(apiFile,
          contains("token: String.fromEnvironment('ORDERS_API_TOKEN')"));
    });
  });
}
