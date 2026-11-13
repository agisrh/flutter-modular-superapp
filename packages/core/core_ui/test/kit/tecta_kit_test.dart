import 'package:core_ui/src/kit/tecta/kit_tecta.dart' as tecta;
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
  group('Tecta UI Kit implementation', () {
    group('AppButton', () {
      testWidgets('renders label and handles tap', (tester) async {
        var tapped = false;
        await tester.pumpWidget(
          _wrap(
            tecta.AppButton(
              label: 'Submit',
              onPressed: () => tapped = true,
            ),
          ),
        );

        expect(find.text('Submit'), findsOneWidget);
        await tester.tap(find.text('Submit'));
        await tester.pump();
        expect(tapped, isTrue);
      });

      testWidgets('is disabled when onPressed is null', (tester) async {
        await tester.pumpWidget(
          _wrap(
            const tecta.AppButton(
              label: 'Disabled',
              onPressed: null,
            ),
          ),
        );

        expect(find.text('Disabled'), findsOneWidget);
      });

      testWidgets('shows loading state', (tester) async {
        await tester.pumpWidget(
          _wrap(
            const tecta.AppButton(
              label: 'Loading Button',
              loading: true,
              onPressed: null,
            ),
          ),
        );

        expect(find.byType(CircularProgressIndicator), findsOneWidget);
      });

      testWidgets('renders variants: contained, outlined, text',
          (tester) async {
        for (final variant in tecta.AppButtonVariant.values) {
          await tester.pumpWidget(
            _wrap(
              tecta.AppButton(
                label: 'Variant ${variant.name}',
                variant: variant,
                onPressed: () {},
              ),
            ),
          );
          expect(find.text('Variant ${variant.name}'), findsOneWidget);
        }
      });
    });

    group('AppTextField', () {
      testWidgets('displays placeholder and initialValue', (tester) async {
        await tester.pumpWidget(
          _wrap(
            const tecta.AppTextField(
              placeholder: 'Enter username',
              initialValue: 'budi',
            ),
          ),
        );

        expect(find.text('budi'), findsOneWidget);
      });

      testWidgets('calls onChanged when text changes', (tester) async {
        String? changedValue;
        await tester.pumpWidget(
          _wrap(
            tecta.AppTextField(
              placeholder: 'Type here',
              onChanged: (val) => changedValue = val,
            ),
          ),
        );

        await tester.enterText(find.byType(TextField), 'hello');
        expect(changedValue, 'hello');
      });

      testWidgets('obscures text when obscureText is true', (tester) async {
        await tester.pumpWidget(
          _wrap(
            const tecta.AppTextField(
              initialValue: 'secret',
              obscureText: true,
            ),
          ),
        );

        final textField = tester.widget<TextField>(find.byType(TextField));
        expect(textField.obscureText, isTrue);
      });
    });

    group('AppSnackbar', () {
      testWidgets('shows message for each variant', (tester) async {
        for (final variant in tecta.AppSnackbarVariant.values) {
          await tester.pumpWidget(
            _wrap(
              Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () => tecta.AppSnackbar.show(
                    context,
                    message: 'Notice ${variant.name}',
                    variant: variant,
                  ),
                  child: const Text('Show'),
                ),
              ),
            ),
          );

          await tester.tap(find.text('Show'));
          await tester.pump();

          expect(find.text('Notice ${variant.name}'), findsOneWidget);
        }
      });
    });

    group('AppEmptyState', () {
      testWidgets('renders title and triggers action callback', (tester) async {
        var actionCalled = false;
        await tester.pumpWidget(
          _wrap(
            tecta.AppEmptyState(
              title: 'Empty List',
              description: 'No containers available.',
              actionLabel: 'Refresh',
              onAction: () => actionCalled = true,
            ),
          ),
        );

        expect(find.text('Empty List'), findsOneWidget);
        expect(find.text('No containers available.'), findsOneWidget);
        expect(find.byType(tecta.AppButton), findsOneWidget);

        await tester.tap(find.byType(tecta.AppButton));
        await tester.pump();
        expect(actionCalled, isTrue);
      });
    });

    group('AppTheme', () {
      test('builds light and dark ThemeData', () {
        final light = tecta.AppTheme.build(brightness: Brightness.light);
        final dark = tecta.AppTheme.build(brightness: Brightness.dark);

        expect(light.brightness, Brightness.light);
        expect(dark.brightness, Brightness.dark);
      });
    });
  });
}
