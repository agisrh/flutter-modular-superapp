import 'package:core_api/core_api.dart'; // Provides Failure, SubmissionStatus, etc.
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:auth/src/domain/entities/user_entity.dart';
import 'package:auth/src/domain/usecases/login_usecase.dart';
import 'package:auth/src/config/auth_config.dart';

part 'login_event.dart';
part 'login_state.dart';

@injectable
class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final LoginUseCase _loginUseCase;

  @factoryMethod
  factory LoginBloc.withConfig(
    LoginUseCase loginUseCase,
    AuthConfig authConfig,
  ) =>
      LoginBloc(loginUseCase, authConfig);

  LoginBloc(this._loginUseCase, [AuthConfig? authConfig])
      : super(
          LoginState.initial(
            username: authConfig?.demoCredentials.username ?? '',
            password: authConfig?.demoCredentials.password ?? '',
          ),
        ) {
    on<LoginUsernameChanged>(_onUsernameChanged);
    on<LoginPasswordChanged>(_onPasswordChanged);
    on<LoginPasswordVisibilityToggled>(_onPasswordVisibilityToggled);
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

  void _onPasswordVisibilityToggled(
    LoginPasswordVisibilityToggled event,
    Emitter<LoginState> emit,
  ) {
    emit(state.copyWith(obscurePassword: !state.obscurePassword));
  }

  Future<void> _onSubmitted(
    LoginSubmitted event,
    Emitter<LoginState> emit,
  ) async {
    if (!state.isFormValid) return;

    // 1. Reset status to Submitting to clear previous Success/Failure
    emit(state.copyWith(submissionStatus: const SubmittingStatus()));

    final result = await _loginUseCase(
      LoginParams(
        username: state.username,
        password: state.password,
      ),
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          submissionStatus: LoginSubmissionFailure(
            failure.message,
            errorCode: failure.errorCode,
          ),
        ),
      ),
      (user) => emit(
        state.copyWith(
          submissionStatus: SubmissionSuccess<UserEntity>(user),
        ),
      ),
    );
  }
}
