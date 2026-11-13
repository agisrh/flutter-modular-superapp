import 'package:flutter/material.dart';
import 'package:home/src/presentation/widgets/home_menu_card.dart';
import 'package:home/src/presentation/widgets/home_menu_item.dart';

/// The feature tiles in two columns.
class HomeMenuGrid extends StatelessWidget {
  const HomeMenuGrid({super.key, required this.items, required this.onTap});

  final List<HomeMenuItem> items;
  final ValueChanged<HomeMenuItem> onTap;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.15,
      ),
      itemBuilder: (context, index) =>
          HomeMenuCard(item: items[index], onTap: () => onTap(items[index])),
    );
  }
}
