import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

void main() {
  group('AppTextField Widget Tests', () {
    testWidgets('renders label and placeholder', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppTextField(
              label: 'Username',
              placeholder: 'Enter username',
            ),
          ),
        ),
      );

      expect(find.text('Username'), findsOneWidget);
      expect(find.text('Enter username'), findsOneWidget);
    });

    testWidgets('calls onChanged when text is entered', (tester) async {
      String value = '';
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppTextField(
              label: 'Input',
              onChanged: (val) => value = val,
            ),
          ),
        ),
      );

      await tester.enterText(find.byType(TextFormField), 'Hello');
      expect(value, 'Hello');
    });

    testWidgets('toggles password visibility when eye icon is tapped', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppTextField(
              label: 'Password',
              isPassword: true,
            ),
          ),
        ),
      );

      // Initially obscured
      final textField = tester.widget<TextField>(find.byType(TextField));
      expect(textField.obscureText, isTrue);

      // Tap toggle
      await tester.tap(find.byIcon(LucideIcons.eye));
      await tester.pump();

      // Now visible
      final toggledField = tester.widget<TextField>(find.byType(TextField));
      expect(toggledField.obscureText, isFalse);
    });

    testWidgets('shows error text when provided', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppTextField(
              label: 'Field',
              errorText: 'Required field',
            ),
          ),
        ),
      );

      expect(find.text('Required field'), findsOneWidget);
    });
  });
}
