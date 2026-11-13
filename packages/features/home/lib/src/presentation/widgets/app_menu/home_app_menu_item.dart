import 'package:flutter/material.dart';

/// UI model representing an operational application accessible from Home.
class HomeAppMenuItem {
  const HomeAppMenuItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.icon,
    required this.color,
  });

  final String id;
  final String title;
  final String subtitle;
  final String description;
  final String icon;
  final Color color;
}

