import 'package:flutter/material.dart';

/// What the Home grid needs to show one feature.
class HomeMenuItem {
  const HomeMenuItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  final String id;
  final String title;
  final String subtitle;
  final String icon;
  final Color color;
}
