import 'package:core_api/core_api.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:home/src/domain/entities/resolved_feature_menu_entity.dart';
import 'package:home/src/domain/usecases/get_visible_home_menus_usecase.dart';
import 'package:injectable/injectable.dart';

part 'home_menu_event.dart';
part 'home_menu_state.dart';

/// Loads operational module menus installed in the app and allowed by backend.
@injectable
class HomeMenuBloc extends Bloc<HomeMenuEvent, HomeMenuState> {
  HomeMenuBloc(this._getVisibleHomeMenus) : super(HomeMenuState.initial()) {
    on<HomeMenuRequested>(_onMenuRequested);
  }

  final GetVisibleHomeMenusUseCase _getVisibleHomeMenus;

  Future<void> _onMenuRequested(
      HomeMenuRequested event, Emitter<HomeMenuState> emit) async {
    emit(
      state.copyWith(
        status: HomeMenuStatus.loading,
        errorMessage: null,
        permissionsUnavailable: false,
      ),
    );

    final result = await _getVisibleHomeMenus(NoParams());
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: HomeMenuStatus.failure,
          errorMessage: failure.message,
          permissionsUnavailable: false,
        ),
      ),
      (menuResult) => emit(
        state.copyWith(
          status: HomeMenuStatus.loaded,
          menus: menuResult.menus,
          permissionsUnavailable: menuResult.permissionsUnavailable,
          errorMessage: null,
        ),
      ),
    );
  }
}
