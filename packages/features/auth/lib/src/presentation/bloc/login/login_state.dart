part of 'login_bloc.dart';

/// A [SubmissionFailure] that keeps the failure's machine-readable [errorCode].
class LoginSubmissionFailure extends SubmissionFailure {
  final String? errorCode;

  const LoginSubmissionFailure(super.message, {this.errorCode});

  @override
  List<Object?> get props => [message, errorCode];
}

/// [LoginState] maintains the state of the login form and submission status.
class LoginState extends Equatable {
  final LoginIdentifier identifierType;
  final String identifier;
  final String password;
  final bool obscurePassword;
  final SubmissionStatus submissionStatus;

  const LoginState({
    this.identifierType = LoginIdentifier.username,
    this.identifier = '',
    this.password = '',
    this.obscurePassword = true,
    this.submissionStatus = const InitialStatus(),
  });

  /// Creates the initial login state, optionally seeded by DI config.
  factory LoginState.initial({
    LoginIdentifier identifierType = LoginIdentifier.username,
    String identifier = '',
    String password = '',
  }) {
    return LoginState(
      identifierType: identifierType,
      identifier: identifier,
      password: password,
    );
  }

  /// Helper to check if the current input is valid.
  bool get isFormValid =>
      identifierType.isValid(identifier) && password.isNotEmpty;

  /// Creates a copy of the state with some fields replaced.
  LoginState copyWith({
    String? identifier,
    String? password,
    bool? obscurePassword,
    SubmissionStatus? submissionStatus,
  }) {
    return LoginState(
      identifierType: identifierType,
      identifier: identifier ?? this.identifier,
      password: password ?? this.password,
      obscurePassword: obscurePassword ?? this.obscurePassword,
      submissionStatus: submissionStatus ?? this.submissionStatus,
    );
  }

  @override
  List<Object?> get props => [
        identifierType,
        identifier,
        password,
        obscurePassword,
        submissionStatus,
      ];
}
