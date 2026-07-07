import 'package:get_it/get_it.dart';
import 'package:core_api/core_api.dart'; // Provides Failure, SubmissionStatus, etc.
import 'package:demo_mode/demo_mode.dart';
import 'package:equatable/equatable.dart';
import 'package:core_utils/core_utils.dart';
import 'package:injectable/injectable.dart';
import 'package:core_config/core_config.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:core_storage/core_storage.dart';
import 'package:auth/src/data/models/device_model.dart';
import 'package:auth/src/domain/entities/user_entity.dart';
import 'package:auth/src/domain/usecases/login_usecase.dart';

part 'login_event.dart';
part 'login_state.dart';

@injectable
class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final LoginUseCase _loginUseCase;

  LoginBloc(this._loginUseCase) : super(LoginState.initial()) {
    on<LoginUsernameChanged>(_onUsernameChanged);
    on<LoginPasswordChanged>(_onPasswordChanged);
    on<LoginSubmitted>(_onSubmitted);
    on<LoginStatusReset>(_onStatusReset);
  }

  void _onUsernameChanged(
    LoginUsernameChanged event,
    Emitter<LoginState> emit,
  ) {
    emit(state.copyWith(username: event.username, submissionStatus: const InitialStatus()));
  }

  void _onPasswordChanged(
    LoginPasswordChanged event,
    Emitter<LoginState> emit,
  ) {
    emit(state.copyWith(password: event.password, submissionStatus: const InitialStatus()));
  }

  void _onStatusReset(
    LoginStatusReset event,
    Emitter<LoginState> emit,
  ) {
    emit(state.copyWith(submissionStatus: const InitialStatus()));
  }

  Future<void> _onSubmitted(
    LoginSubmitted event,
    Emitter<LoginState> emit,
  ) async {
    if (!state.isFormValid) return;

    // 1. Reset status to Submitting to clear previous Success/Failure
    emit(state.copyWith(submissionStatus: const SubmittingStatus()));

    final storage = GetIt.I<AppStorage>();
    final fcmToken = storage.fcmToken;

    final info = await DeviceInfoHelper.getDeviceInfo();

    final deviceInfo = DeviceModel(
      systemVersion: info.systemVersion,
      sdk: info.sdk,
      manufacturer: info.manufacturer,
      brand: info.brand,
      model: info.model,
      appVersion: info.appVersion,
      loginDate: DateTime.now().toIso8601String(),
      userid: state.username,
    );

    final result = await _loginUseCase(
      LoginParams(
        username: state.username,
        password: state.password,
        fcmToken: fcmToken,
        refreshToken: "",
        deviceInfo: deviceInfo,
      ),
    );

    result.fold(
      (failure) => emit(state.copyWith(submissionStatus: SubmissionFailure(failure.message))),
      (user) => emit(state.copyWith(submissionStatus: SubmissionSuccess<UserEntity>(user))),
    );
  }
}
