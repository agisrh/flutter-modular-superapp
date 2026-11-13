import 'package:core_api/core_api.dart';
import 'package:home/src/domain/entities/feature_permission_entity.dart';

/// DTO mapping backend module permission entries from API JSON.
class FeaturePermissionModel extends FeaturePermissionEntity {
  const FeaturePermissionModel({
    required super.code,
    required super.enabled,
    super.order,
  });

  factory FeaturePermissionModel.fromJson(Map<String, dynamic> json) {
    return FeaturePermissionModel(
      code: json['code'] as String? ?? '',
      enabled: json['enabled'] as bool? ?? true,
      order: (json['order'] as num?)?.toInt(),
    );
  }

  /// Parses module permission items from the standardized `data.items` envelope
  /// (as well as legacy `modules` / `items` payloads).
  static List<FeaturePermissionModel> listFromResponseJson(dynamic json) {
    return ApiResponse.unwrapItems(json)
        .map(FeaturePermissionModel.fromJson)
        .where((item) => item.normalizedCode.isNotEmpty)
        .toList();
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'enabled': enabled,
      'order': order,
    };
  }
}
