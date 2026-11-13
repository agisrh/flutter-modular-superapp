import 'package:auth/auth.dart';
import 'package:core_api/core_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/auth_mocks.dart';

void main() {
  late MockAuthRepository repository;
  late LoginUseCase useCase;

  const params = LoginParams(username: 'demo', password: 'secret');
  const user = UserEntity(accessToken: 'access', refreshToken: 'refresh');

  setUp(() {
    repository = MockAuthRepository();
    useCase = LoginUseCase(repository);
  });

  group('LoginUseCase', () {
    test('forwards credentials to the repository and returns the user', () async {
      when(
        () => repository.login(username: 'demo', password: 'secret'),
      ).thenAnswer((_) async => const Right(user));

      final result = await useCase(params);

      expect(result, const Right<Failure, UserEntity>(user));
      verify(
        () => repository.login(username: 'demo', password: 'secret'),
      ).called(1);
    });

    test('returns the repository failure unchanged', () async {
      const failure = AuthFailure('Username or password is incorrect.');
      when(
        () => repository.login(
          username: any(named: 'username'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => const Left(failure));

      final result = await useCase(params);

      expect(result, const Left<Failure, UserEntity>(failure));
    });
  });
}
