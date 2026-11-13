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
  final String username;
  final String password;
  final bool obscurePassword;
  final SubmissionStatus submissionStatus;

  const LoginState({
    this.username = '',
    this.password = '',
    this.obscurePassword = true,
    this.submissionStatus = const InitialStatus(),
  });

  /// Creates the initial login state, optionally seeded by DI config.
  factory LoginState.initial({String username = '', String password = ''}) {
    return LoginState(username: username, password: password);
  }

  /// Helper to check if the current input is valid.
  bool get isFormValid => username.isNotEmpty && password.isNotEmpty;

  /// Creates a copy of the state with some fields replaced.
  LoginState copyWith({
    String? username,
    String? password,
    bool? obscurePassword,
    SubmissionStatus? submissionStatus,
  }) {
    return LoginState(
      username: username ?? this.username,
      password: password ?? this.password,
      obscurePassword: obscurePassword ?? this.obscurePassword,
      submissionStatus: submissionStatus ?? this.submissionStatus,
    );
  }

  @override
  List<Object?> get props => [
        username,
        password,
        obscurePassword,
        submissionStatus,
      ];
}
