import 'package:equatable/equatable.dart';
import 'package:home/src/domain/entities/resolved_feature_menu_entity.dart';

/// Aggregates the resolved home menu cards and whether backend permission API
/// checks could not be completed.
class HomeMenuResult extends Equatable {
  const HomeMenuResult({
    required this.menus,
    this.permissionsUnavailable = false,
  });

  /// The list of resolved, ordered feature menu entries visible to the user.
  final List<ResolvedFeatureMenuEntity> menus;

  /// True when the permissions API call failed but public modules were recovered.
  final bool permissionsUnavailable;

  @override
  List<Object?> get props => [menus, permissionsUnavailable];
}
