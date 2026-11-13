import 'package:core_config/core_config.dart';
import 'package:equatable/equatable.dart';

/// Pairs a compiled [FeatureMenuEntry] with its resolved display order.
class ResolvedFeatureMenuEntity extends Equatable {
  const ResolvedFeatureMenuEntity({
    required this.entry,
    required this.order,
  });

  final FeatureMenuEntry entry;
  final int order;

  @override
  List<Object?> get props => [entry.normalizedId, entry.routePath, order];
}
