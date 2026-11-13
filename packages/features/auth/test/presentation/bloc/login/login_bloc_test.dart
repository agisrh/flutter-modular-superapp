import 'package:core_api/core_api.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:auth/auth.dart';
import 'package:auth/src/domain/auth_error_codes.dart';

import '../../../helpers/auth_mocks.dart';

void main() {
  late MockLoginUseCase mockLoginUseCase;
  late LoginBloc loginBloc;

  setUpAll(() {
    registerFallbackValue(const LoginParams(identifier: '', password: ''));
  });

  setUp(() {
    mockLoginUseCase = MockLoginUseCase();
    loginBloc = LoginBloc(mockLoginUseCase);
  });

  tearDown(() {
    loginBloc.close();
  });

  group('LoginBloc Unit Tests', () {
    test('seeds initial credentials from AuthConfig when provided', () {
      final config = AuthConfig()
        ..demoCredentials = const AuthDemoCredentials(
          identifier: 'demo',
          password: 'secret',
        );
      final seededBloc = LoginBloc(mockLoginUseCase, config);
      expect(seededBloc.state.identifier, 'demo');
      expect(seededBloc.state.password, 'secret');
      seededBloc.close();
    });

    test('initial state should be LoginState() with InitialStatus', () {
      expect(loginBloc.state.submissionStatus, isA<InitialStatus>());
      // If run without --dart-define, isDemoMode is false
      expect(loginBloc.state.identifier, '');
    });

    blocTest<LoginBloc, LoginState>(
      'emits updated state when LoginIdentifierChanged is added',
      build: () => loginBloc,
      act: (bloc) => bloc.add(const LoginIdentifierChanged('testuser')),
      expect: () => [
        const LoginState(
            identifier: 'testuser', submissionStatus: InitialStatus()),
      ],
    );

    blocTest<LoginBloc, LoginState>(
      'emits updated state when LoginPasswordChanged is added',
      build: () => loginBloc,
      act: (bloc) => bloc.add(const LoginPasswordChanged('password123')),
      expect: () => [
        const LoginState(
            password: 'password123', submissionStatus: InitialStatus()),
      ],
    );

    blocTest<LoginBloc, LoginState>(
      'toggles obscurePassword when LoginPasswordVisibilityToggled is added',
      build: () => loginBloc,
      act: (bloc) {
        bloc.add(const LoginPasswordVisibilityToggled());
        bloc.add(const LoginPasswordVisibilityToggled());
      },
      expect: () => [
        const LoginState(obscurePassword: false),
        const LoginState(obscurePassword: true),
      ],
    );

    const credentials = LoginParams(identifier: 'demo', password: 'secret');
    const user = UserEntity(accessToken: 'access', refreshToken: 'refresh');

    blocTest<LoginBloc, LoginState>(
      'emits Submitting then Success when LoginSubmitted succeeds',
      build: () {
        when(() => mockLoginUseCase(credentials))
            .thenAnswer((_) async => const Right(user));
        return loginBloc;
      },
      seed: () => const LoginState(identifier: 'demo', password: 'secret'),
      act: (bloc) => bloc.add(const LoginSubmitted()),
      expect: () => [
        const LoginState(
          identifier: 'demo',
          password: 'secret',
          submissionStatus: SubmittingStatus(),
        ),
        const LoginState(
          identifier: 'demo',
          password: 'secret',
          submissionStatus: SubmissionSuccess<UserEntity>(user),
        ),
      ],
      verify: (_) => verify(() => mockLoginUseCase(credentials)).called(1),
    );

    blocTest<LoginBloc, LoginState>(
      'emits Submitting then LoginSubmissionFailure carrying the error code',
      build: () {
        when(() => mockLoginUseCase(credentials)).thenAnswer(
          (_) async => const Left(
            AuthFailure(
              'no token',
              errorCode: AuthErrorCodes.emptyAccessToken,
            ),
          ),
        );
        return loginBloc;
      },
      seed: () => const LoginState(identifier: 'demo', password: 'secret'),
      act: (bloc) => bloc.add(const LoginSubmitted()),
      expect: () => [
        const LoginState(
          identifier: 'demo',
          password: 'secret',
          submissionStatus: SubmittingStatus(),
        ),
        const LoginState(
          identifier: 'demo',
          password: 'secret',
          submissionStatus: LoginSubmissionFailure(
            'no token',
            errorCode: AuthErrorCodes.emptyAccessToken,
          ),
        ),
      ],
    );

    blocTest<LoginBloc, LoginState>(
      'does nothing when LoginSubmitted is added with an invalid form',
      build: () => loginBloc,
      act: (bloc) => bloc.add(const LoginSubmitted()),
      expect: () => <LoginState>[],
      verify: (_) => verifyNever(() => mockLoginUseCase(any())),
    );

    blocTest<LoginBloc, LoginState>(
      'resets the submission status when LoginStatusReset is added',
      build: () => loginBloc,
      seed: () => const LoginState(
        submissionStatus: SubmissionFailure('nope'),
      ),
      act: (bloc) => bloc.add(const LoginStatusReset()),
      expect: () => [const LoginState()],
    );
  });
}
