import 'package:core_api/core_api.dart';
import 'package:home/src/data/models/feature_permission_model.dart';
import 'package:injectable/injectable.dart';

/// Data source returning module permissions granted to the current user.
abstract class HomeMenuDataSource {
  Future<List<FeaturePermissionModel>> getModulePermissions();
}

/// Fetches module permissions from `GET api/v1/modules` via
/// [CoreApiService] (intercepted by `demo_mode` when `DEMO_MODE` is enabled).
@LazySingleton(as: HomeMenuDataSource)
class HomeMenuDataSourceImpl implements HomeMenuDataSource {
  const HomeMenuDataSourceImpl(this._apiService);

  final CoreApiService _apiService;

  @override
  Future<List<FeaturePermissionModel>> getModulePermissions() async {
    final response = await _apiService.call(
      'api/v1/modules',
      method: MethodRequest.GET,
    );
    return FeaturePermissionModel.listFromResponseJson(response.data);
  }
}
