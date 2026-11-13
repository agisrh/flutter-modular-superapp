import 'package:core_api/core_api.dart';
import 'package:home/src/domain/entities/home_menu_result.dart';
import 'package:home/src/domain/repositories/home_menu_repository.dart';
import 'package:injectable/injectable.dart';

/// Fetches the operational modules visible to the current user on Home.
@lazySingleton
class GetVisibleHomeMenusUseCase implements UseCase<HomeMenuResult, NoParams> {
  const GetVisibleHomeMenusUseCase(this._repository);

  final HomeMenuRepository _repository;

  @override
  Future<Either<Failure, HomeMenuResult>> call(NoParams params) {
    return _repository.getVisibleMenus();
  }
}
