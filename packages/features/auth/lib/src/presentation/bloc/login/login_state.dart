part of 'login_bloc.dart';

/// [LoginState] maintains the state of the login form and submission status.
class LoginState extends Equatable {
  final String username;
  final String password;
  final SubmissionStatus submissionStatus;

  const LoginState({
    this.username = '',
    this.password = '',
    this.submissionStatus = const InitialStatus(),
  });

  /// Factory constructor to handle environment-specific initialization,
  /// such as pre-filling credentials for Demo Mode.
  factory LoginState.initial() {
    if (AppEnv.features.isDemoMode) {
      return const LoginState(
        username: DemoData.username,
        password: DemoData.password,
      );
    }
    return const LoginState();
  }

  /// Helper to check if the current input is valid.
  bool get isFormValid => username.isNotEmpty && password.isNotEmpty;

  /// Creates a copy of the state with some fields replaced.
  LoginState copyWith({
    String? username,
    String? password,
    SubmissionStatus? submissionStatus,
  }) {
    return LoginState(
      username: username ?? this.username,
      password: password ?? this.password,
      submissionStatus: submissionStatus ?? this.submissionStatus,
    );
  }

  @override
  List<Object?> get props => [username, password, submissionStatus];
}
