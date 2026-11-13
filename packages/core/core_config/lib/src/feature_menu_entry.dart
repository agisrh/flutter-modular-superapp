import 'package:flutter/material.dart';

/// Access policy determining whether a menu entry requires backend permission.
enum MenuAccess {
  /// Visible to all users without backend permission API check, unless backend explicitly disables it.
  public,

  /// Visible only when backend module permissions include it with `enabled: true`.
  permission,
}

/// Builder for localized menu copy resolved against the active [BuildContext].
typedef FeatureLocalizedTextBuilder = String Function(BuildContext context);

/// Metadata describing a feature module's launcher tile on the Home dashboard.
///
/// Each feature package owns its own visual identity ([color], [icon]),
/// localized labels ([titleBuilder], [subtitleBuilder], [descriptionBuilder]),
/// access policy ([access]), and entry [routePath], keeping `home` decoupled from
/// concrete features.
class FeatureMenuEntry {
  const FeatureMenuEntry({
    required this.id,
    required this.routePath,
    required this.icon,
    required this.color,
    required this.titleBuilder,
    required this.subtitleBuilder,
    required this.descriptionBuilder,
    this.order = 0,
    this.access = MenuAccess.permission,
  });

  /// Unique feature identifier matched against backend module permissions
  /// (e.g. `'orders'`, `'reports'`).
  final String id;

  /// GoRouter destination pushed when the user taps this menu card.
  final String routePath;

  /// Solar icon constant string (e.g. `SolarIcons.box`).
  final String icon;

  /// Primary brand/accent color for the menu card.
  final Color color;

  /// Default display order when the backend does not specify one.
  final int order;

  /// Access policy for this menu entry. Defaults to [MenuAccess.permission].
  final MenuAccess access;

  final FeatureLocalizedTextBuilder titleBuilder;
  final FeatureLocalizedTextBuilder subtitleBuilder;
  final FeatureLocalizedTextBuilder descriptionBuilder;

  String get normalizedId => id.trim().toLowerCase();
}
