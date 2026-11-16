import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    home: Scaffold(
      body: child,
    ),
  );
}

void main() {
  group('AppEmptyState', () {
    testWidgets('renders title and description', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const AppEmptyState(
            illustration: SizedBox(),
            title: 'No Data',
            description: 'Please reload this page later.',
          ),
        ),
      );

      expect(find.text('No Data'), findsOneWidget);
      expect(find.text('Please reload this page later.'), findsOneWidget);
    });

    testWidgets('does not render empty text when description is null',
        (tester) async {
      await tester.pumpWidget(
        _wrap(
          const AppEmptyState(
            illustration: SizedBox(),
            title: 'Title Only',
          ),
        ),
      );

      expect(find.text('Title Only'), findsOneWidget);
      expect(find.text(''), findsNothing);
      expect(find.byType(Text), findsOneWidget);
    });

    testWidgets('renders action button and triggers callback on tap',
        (tester) async {
      var tapped = false;

      await tester.pumpWidget(
        _wrap(
          AppEmptyState(
            illustration: const SizedBox(),
            title: 'Failed to Load',
            description: 'Connection lost.',
            actionLabel: 'Try Again',
            onAction: () => tapped = true,
          ),
        ),
      );

      final buttonFinder = find.widgetWithText(AppButton, 'Try Again');
      expect(buttonFinder, findsOneWidget);

      await tester.tap(buttonFinder);
      await tester.pump();

      expect(tapped, isTrue);
    });

    testWidgets('does not render action button when actionLabel is null',
        (tester) async {
      await tester.pumpWidget(
        _wrap(
          const AppEmptyState(
            illustration: SizedBox(),
            title: 'No Action',
            description: 'Static information only.',
          ),
        ),
      );

      expect(find.byType(AppButton), findsNothing);
    });

    testWidgets('renders custom action widget when action is provided',
        (tester) async {
      await tester.pumpWidget(
        _wrap(
          const AppEmptyState(
            illustration: SizedBox(),
            title: 'Custom Action',
            action: ElevatedButton(
              onPressed: null,
              child: Text('Custom'),
            ),
          ),
        ),
      );

      expect(find.text('Custom'), findsOneWidget);
      expect(find.byType(ElevatedButton), findsOneWidget);
      expect(find.byType(AppButton), findsNothing);
    });

    testWidgets('renders without error when compact is true', (tester) async {
      await tester.pumpWidget(
        _wrap(
          AppEmptyState(
            compact: true,
            illustration: const SizedBox(),
            title: 'Compact Mode',
            description: 'Smaller layout for inline use.',
            actionLabel: 'Compact Action',
            onAction: () {},
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Compact Mode'), findsOneWidget);
      expect(find.text('Smaller layout for inline use.'), findsOneWidget);
      expect(find.text('Compact Action'), findsOneWidget);
    });

    test('variants define asset paths correctly', () {
      for (final variant in AppEmptyStateVariant.values) {
        expect(variant.assetPath, isNotEmpty);
        expect(variant.assetPath.endsWith('.svg'), isTrue);
      }
    });
  });
}
