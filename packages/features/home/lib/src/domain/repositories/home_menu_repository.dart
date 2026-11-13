import 'package:core_api/core_api.dart';
import 'package:home/src/domain/entities/home_menu_result.dart';

abstract class HomeMenuRepository {
  Future<Either<Failure, HomeMenuResult>> getVisibleMenus();
}
