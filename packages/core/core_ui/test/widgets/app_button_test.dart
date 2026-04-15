import 'package:core_ui/src/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppButton Widget Tests', () {
    testWidgets('renders button with correct text', (tester) async {
      const buttonText = 'Click Me';
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppButton(text: buttonText),
          ),
        ),
      );

      expect(find.text(buttonText), findsOneWidget);
    });

    testWidgets('triggers onPressed when clicked and enabled', (tester) async {
      bool isPressed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppButton(
              text: 'Tap',
              onPressed: () => isPressed = true,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(AppButton));
      expect(isPressed, isTrue);
    });

    testWidgets('does not trigger onPressed when disabled', (tester) async {
      bool isPressed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppButton(
              text: 'Tap',
              isEnabled: false,
              onPressed: () => isPressed = true,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(AppButton));
      expect(isPressed, isFalse);
    });

    testWidgets('shows loading indicator when isLoading is true', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppButton(
              text: 'Loading',
              isLoading: true,
            ),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Loading'), findsNothing);
    });
  });
}
