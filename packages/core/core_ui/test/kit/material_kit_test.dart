import 'package:core_ui/src/kit/material/kit_material.dart' as material;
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
  group('Material UI Kit implementation', () {
    group('AppButton', () {
      testWidgets('renders label and handles tap', (tester) async {
        var tapped = false;
        await tester.pumpWidget(
          _wrap(
            material.AppButton(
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
            const material.AppButton(
              label: 'Disabled',
              onPressed: null,
            ),
          ),
        );

        final btn = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
        expect(btn.onPressed, isNull);
      });

      testWidgets('shows loading state and disables tap', (tester) async {
        await tester.pumpWidget(
          _wrap(
            material.AppButton(
              label: 'Loading Button',
              loading: true,
              onPressed: () {},
            ),
          ),
        );

        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        final btn = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
        expect(btn.onPressed, isNull);
      });

      testWidgets('renders variants: contained, outlined, text',
          (tester) async {
        await tester.pumpWidget(
          _wrap(
            material.AppButton(
              label: 'Contained',
              variant: material.AppButtonVariant.contained,
              onPressed: () {},
            ),
          ),
        );
        expect(find.byType(ElevatedButton), findsOneWidget);

        await tester.pumpWidget(
          _wrap(
            material.AppButton(
              label: 'Outlined',
              variant: material.AppButtonVariant.outlined,
              onPressed: () {},
            ),
          ),
        );
        expect(find.byType(OutlinedButton), findsOneWidget);

        await tester.pumpWidget(
          _wrap(
            material.AppButton(
              label: 'Text',
              variant: material.AppButtonVariant.text,
              onPressed: () {},
            ),
          ),
        );
        expect(find.byType(TextButton), findsOneWidget);
      });
    });

    group('AppTextField', () {
      testWidgets('displays placeholder and initialValue', (tester) async {
        await tester.pumpWidget(
          _wrap(
            const material.AppTextField(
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
            material.AppTextField(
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
            const material.AppTextField(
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
        for (final variant in material.AppSnackbarVariant.values) {
          await tester.pumpWidget(
            _wrap(
              Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () => material.AppSnackbar.show(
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
      testWidgets('renders title, description and triggers action callback',
          (tester) async {
        var actionCalled = false;
        await tester.pumpWidget(
          _wrap(
            material.AppEmptyState(
              title: 'Empty List',
              description: 'No containers available.',
              actionLabel: 'Refresh',
              onAction: () => actionCalled = true,
            ),
          ),
        );

        expect(find.text('Empty List'), findsOneWidget);
        expect(find.text('No containers available.'), findsOneWidget);
        expect(find.byType(material.AppButton), findsOneWidget);

        await tester.tap(find.byType(material.AppButton));
        await tester.pump();
        expect(actionCalled, isTrue);
      });
    });

    group('AppTheme', () {
      test('builds light and dark ThemeData', () {
        final light = material.AppTheme.build(brightness: Brightness.light);
        final dark = material.AppTheme.build(brightness: Brightness.dark);

        expect(light.brightness, Brightness.light);
        expect(dark.brightness, Brightness.dark);
      });
    });
  });
}
