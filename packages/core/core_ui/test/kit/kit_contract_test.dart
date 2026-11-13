// Upstream-only: compares both kits. It imports both implementations, so it is
// deleted together with the unused kit when a project picks a single UI kit.
import 'package:core_ui/src/kit/material/kit_material.dart' as material;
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
  group('Contract parity test between Tecta and Material kits', () {
    testWidgets('both kits build equivalent button widgets with same contract',
        (tester) async {
      Widget buildKitButton({
        required bool isTecta,
        required String label,
        required VoidCallback? onPressed,
      }) {
        if (isTecta) {
          return tecta.AppButton(label: label, onPressed: onPressed);
        } else {
          return material.AppButton(label: label, onPressed: onPressed);
        }
      }

      for (final isTecta in [true, false]) {
        var tapped = false;
        await tester.pumpWidget(
          _wrap(
            buildKitButton(
              isTecta: isTecta,
              label: 'Test Parity',
              onPressed: () => tapped = true,
            ),
          ),
        );

        expect(find.text('Test Parity'), findsOneWidget);
        await tester.tap(find.text('Test Parity'));
        await tester.pump();
        expect(tapped, isTrue);
      }
    });

    testWidgets(
        'both kits build equivalent empty state widgets with same contract',
        (tester) async {
      Widget buildKitEmptyState({
        required bool isTecta,
        required String title,
        required String description,
      }) {
        if (isTecta) {
          return tecta.AppEmptyState(
            title: title,
            description: description,
          );
        } else {
          return material.AppEmptyState(
            title: title,
            description: description,
          );
        }
      }

      for (final isTecta in [true, false]) {
        await tester.pumpWidget(
          _wrap(
            buildKitEmptyState(
              isTecta: isTecta,
              title: 'Parity Title',
              description: 'Parity Description',
            ),
          ),
        );

        expect(find.text('Parity Title'), findsOneWidget);
        expect(find.text('Parity Description'), findsOneWidget);
      }
    });
  });
}
