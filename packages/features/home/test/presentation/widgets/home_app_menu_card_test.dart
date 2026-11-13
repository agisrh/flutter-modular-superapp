import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home/src/presentation/widgets/app_menu/home_app_menu_card.dart';
import 'package:home/src/presentation/widgets/app_menu/home_app_menu_item.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    home: Scaffold(
      body: child,
    ),
  );
}

void main() {
  group('HomeAppMenuCard', () {
    const fullItem = HomeAppMenuItem(
      id: 'orders',
      title: 'Orders',
      subtitle: 'Container monitoring',
      description: 'Logging and tracking of container movements in the field.',
      icon: SolarIcons.box,
      color: Color(0xFF2563EB),
    );

    const emptySubtitleAndDescItem = HomeAppMenuItem(
      id: 'simple',
      title: 'Simple App',
      subtitle: '',
      description: '   ',
      icon: SolarIcons.widget2,
      color: Color(0xFF1B73D1),
    );

    testWidgets('grid mode renders subtitle when non-empty', (tester) async {
      await tester.pumpWidget(
        _wrap(
          HomeAppMenuCard(
            app: fullItem,
            isListMode: false,
            onTap: () {},
          ),
        ),
      );

      expect(find.text('Orders'), findsOneWidget);
      expect(find.text('Container monitoring'), findsOneWidget);
    });

    testWidgets('grid mode omits subtitle when empty or whitespace', (tester) async {
      await tester.pumpWidget(
        _wrap(
          HomeAppMenuCard(
            app: emptySubtitleAndDescItem,
            isListMode: false,
            onTap: () {},
          ),
        ),
      );

      expect(find.text('Simple App'), findsOneWidget);
      expect(find.byType(Text), findsOneWidget);
    });

    testWidgets('list mode renders description when non-empty', (tester) async {
      await tester.pumpWidget(
        _wrap(
          HomeAppMenuCard(
            app: fullItem,
            isListMode: true,
            onTap: () {},
          ),
        ),
      );

      expect(find.text('Orders'), findsOneWidget);
      expect(
        find.text('Logging and tracking of container movements in the field.'),
        findsOneWidget,
      );
    });

    testWidgets('list mode omits description when empty or whitespace', (tester) async {
      await tester.pumpWidget(
        _wrap(
          HomeAppMenuCard(
            app: emptySubtitleAndDescItem,
            isListMode: true,
            onTap: () {},
          ),
        ),
      );

      expect(find.text('Simple App'), findsOneWidget);
      expect(find.byType(Text), findsOneWidget);
    });

    testWidgets('triggers onTap callback when tapped', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        _wrap(
          HomeAppMenuCard(
            app: fullItem,
            isListMode: false,
            onTap: () => tapped = true,
          ),
        ),
      );

      await tester.tap(find.byType(HomeAppMenuCard));
      await tester.pump();
      expect(tapped, isTrue);
    });
  });
}
