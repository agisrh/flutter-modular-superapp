import 'package:equatable/equatable.dart';

/// Backend-granted permission and ordering metadata for a single module code.
class FeaturePermissionEntity extends Equatable {
  const FeaturePermissionEntity({
    required this.code,
    required this.enabled,
    this.order,
  });

  final String code;
  final bool enabled;
  final int? order;

  String get normalizedCode => code.trim().toLowerCase();

  @override
  List<Object?> get props => [code, enabled, order];
}
