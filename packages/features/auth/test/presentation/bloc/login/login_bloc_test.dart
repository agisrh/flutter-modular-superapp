import 'package:core_api/core_api.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:auth/src/presentation/bloc/login/login_bloc.dart';

import '../../../helpers/auth_mocks.dart';

void main() {
  late MockLoginUseCase mockLoginUseCase;
  late LoginBloc loginBloc;

  setUp(() {
    mockLoginUseCase = MockLoginUseCase();
    loginBloc = LoginBloc(mockLoginUseCase);
  });

  tearDown(() {
    loginBloc.close();
  });

  group('LoginBloc Unit Tests', () {
    test('initial state should be LoginState() with InitialStatus', () {
      expect(loginBloc.state.submissionStatus, isA<InitialStatus>());
      // If run without --dart-define, isDemoMode is false
      expect(loginBloc.state.username, '');
    });

    blocTest<LoginBloc, LoginState>(
      'emits updated state when LoginUsernameChanged is added',
      build: () => loginBloc,
      act: (bloc) => bloc.add(const LoginUsernameChanged('testuser')),
      expect: () => [
        const LoginState(username: 'testuser', submissionStatus: InitialStatus()),
      ],
    );

    blocTest<LoginBloc, LoginState>(
      'emits updated state when LoginPasswordChanged is added',
      build: () => loginBloc,
      act: (bloc) => bloc.add(const LoginPasswordChanged('password123')),
      expect: () => [
        const LoginState(password: 'password123', submissionStatus: InitialStatus()),
      ],
    );
  });
}
