import 'package:feature_cli/feature_cli.dart';
import 'package:test/test.dart';

void main() {
  group('MarkerEditor', () {
    test('validateMarkers throws MarkerException when begin marker is missing',
        () {
      expect(
        () => MarkerEditor.validateMarkers(
          content: 'some content without begin marker',
          beginMarker: '// begin',
          endMarker: '// end',
        ),
        throwsA(isA<MarkerException>().having(
          (e) => e.message,
          'message',
          contains('Begin marker "// begin" not found'),
        )),
      );
    });

    test('validateMarkers throws MarkerException when end marker is missing',
        () {
      expect(
        () => MarkerEditor.validateMarkers(
          content: '// begin\nsome content',
          beginMarker: '// begin',
          endMarker: '// end',
        ),
        throwsA(isA<MarkerException>().having(
          (e) => e.message,
          'message',
          contains('End marker "// end" not found'),
        )),
      );
    });

    test(
        'validateMarkers throws MarkerException when end marker precedes begin marker',
        () {
      expect(
        () => MarkerEditor.validateMarkers(
          content: '// end\n// begin',
          beginMarker: '// begin',
          endMarker: '// end',
        ),
        throwsA(isA<MarkerException>()),
      );
    });

    test('insertIntoBlock inserts snippet between markers', () {
      const content = '''// begin
// end''';

      final result = MarkerEditor.insertIntoBlock(
        content: content,
        beginMarker: '// begin',
        endMarker: '// end',
        snippet: 'new line;',
      );

      expect(
        result,
        '''// begin
new line;
// end''',
      );
    });

    test('insertIntoBlock is idempotent when same snippet inserted twice', () {
      const content = '''// begin
// end''';

      final first = MarkerEditor.insertIntoBlock(
        content: content,
        beginMarker: '// begin',
        endMarker: '// end',
        snippet: 'new line;',
      );

      final second = MarkerEditor.insertIntoBlock(
        content: first,
        beginMarker: '// begin',
        endMarker: '// end',
        snippet: 'new line;',
      );

      expect(second, equals(first));
    });

    test('removeFromBlock removes matching lines cleanly', () {
      const content = '''// begin
import 'package:foo/foo.dart';
import 'package:bar/bar.dart';
// end''';

      final result = MarkerEditor.removeFromBlock(
        content: content,
        beginMarker: '// begin',
        endMarker: '// end',
        pattern: RegExp(r'package:foo/'),
      );

      expect(
        result,
        '''// begin
import 'package:bar/bar.dart';
// end''',
      );
    });

    test('removeYamlDependencyFromBlock removes package key and child path',
        () {
      const content = '''# deps begin
  auth:
    path: ../../packages/features/auth
  orders:
    path: ../../packages/features/orders
# deps end''';

      final result = MarkerEditor.removeYamlDependencyFromBlock(
        content: content,
        beginMarker: '# deps begin',
        endMarker: '# deps end',
        packageName: 'orders',
      );

      expect(
        result,
        '''# deps begin
  auth:
    path: ../../packages/features/auth
# deps end''',
      );
    });
  });

  group('FeatureNaming', () {
    test('validates valid snake_case names', () {
      expect(FeatureNaming.isValidName('orders'), isTrue);
      expect(FeatureNaming.isValidName('container_movement'), isTrue);
      expect(FeatureNaming.isValidName('revenue_report_2026'), isTrue);
    });

    test('rejects invalid names', () {
      expect(FeatureNaming.isValidName('Orders'), isFalse);
      expect(FeatureNaming.isValidName('orders-feature'), isFalse);
      expect(FeatureNaming.isValidName('123orders'), isFalse);
      expect(FeatureNaming.isValidName(''), isFalse);
      expect(FeatureNaming.isValidName('orders feature'), isFalse);
    });

    test('converts snake_case to PascalCase correctly', () {
      expect(FeatureNaming.toPascalCase('orders'), 'Orders');
      expect(FeatureNaming.toPascalCase('container_movement'),
          'ContainerMovement');
      expect(FeatureNaming.toPascalCase('revenue_report'), 'RevenueReport');
    });
  });
}
