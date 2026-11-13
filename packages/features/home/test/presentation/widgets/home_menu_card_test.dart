import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home/src/presentation/widgets/home_menu_card.dart';
import 'package:home/src/presentation/widgets/home_menu_grid.dart';
import 'package:home/src/presentation/widgets/home_menu_item.dart';

Widget _wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

const _orders = HomeMenuItem(
  id: 'orders',
  title: 'Orders',
  subtitle: 'Track deliveries',
  icon: SolarIcons.box,
  color: Color(0xFF2563EB),
);

const _plain = HomeMenuItem(
  id: 'plain',
  title: 'Plain',
  subtitle: '   ',
  icon: SolarIcons.widget2,
  color: Color(0xFF2563EB),
);

void main() {
  group('HomeMenuCard', () {
    testWidgets('shows the title and the subtitle', (tester) async {
      await tester.pumpWidget(_wrap(HomeMenuCard(item: _orders, onTap: () {})));

      expect(find.text('Orders'), findsOneWidget);
      expect(find.text('Track deliveries'), findsOneWidget);
    });

    testWidgets('leaves out a blank subtitle', (tester) async {
      await tester.pumpWidget(_wrap(HomeMenuCard(item: _plain, onTap: () {})));

      expect(find.text('Plain'), findsOneWidget);
      expect(find.text('   '), findsNothing);
    });

    testWidgets('calls onTap when pressed', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _wrap(HomeMenuCard(item: _orders, onTap: () => taps++)),
      );

      await tester.tap(find.byType(HomeMenuCard));

      expect(taps, 1);
    });
  });

  group('HomeMenuGrid', () {
    testWidgets('lays the items out in two columns', (tester) async {
      await tester.pumpWidget(
        _wrap(
          HomeMenuGrid(items: const [_orders, _plain, _orders], onTap: (_) {}),
        ),
      );

      final first = tester.getTopLeft(find.byType(HomeMenuCard).at(0));
      final second = tester.getTopLeft(find.byType(HomeMenuCard).at(1));
      final third = tester.getTopLeft(find.byType(HomeMenuCard).at(2));

      expect(second.dy, first.dy);
      expect(second.dx, greaterThan(first.dx));
      expect(third.dx, first.dx);
      expect(third.dy, greaterThan(first.dy));
    });

    testWidgets('reports the tapped item', (tester) async {
      HomeMenuItem? tapped;
      await tester.pumpWidget(
        _wrap(
          HomeMenuGrid(
            items: const [_orders, _plain],
            onTap: (i) => tapped = i,
          ),
        ),
      );

      await tester.tap(find.text('Plain'));

      expect(tapped?.id, 'plain');
    });
  });
}
