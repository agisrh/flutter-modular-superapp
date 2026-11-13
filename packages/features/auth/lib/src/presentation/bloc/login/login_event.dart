part of 'login_bloc.dart';

abstract class LoginEvent extends Equatable {
  const LoginEvent();

  @override
  List<Object?> get props => [];
}

/// Dispatched when the user types in the username field.
class LoginUsernameChanged extends LoginEvent {
  final String username;
  const LoginUsernameChanged(this.username);

  @override
  List<Object?> get props => [username];
}

/// Dispatched when the user types in the password field.
class LoginPasswordChanged extends LoginEvent {
  final String password;
  const LoginPasswordChanged(this.password);

  @override
  List<Object?> get props => [password];
}

/// Dispatched when the user clicks the login button.
class LoginSubmitted extends LoginEvent {
  const LoginSubmitted();
}

/// Dispatched to reset the submission status (e.g. after showing a snackbar).
class LoginStatusReset extends LoginEvent {
  const LoginStatusReset();
}

/// Dispatched when the user toggles password visibility.
class LoginPasswordVisibilityToggled extends LoginEvent {
  const LoginPasswordVisibilityToggled();
}
