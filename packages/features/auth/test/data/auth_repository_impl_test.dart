import 'package:auth/src/data/models/user_model.dart';
import 'package:auth/src/data/repositories/auth_repository_impl.dart';
import 'package:auth/src/domain/auth_error_codes.dart';
import 'package:core_api/core_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/auth_mocks.dart';

void main() {
  late MockAuthRemoteDataSource dataSource;
  late MockAppStorage storage;
  late AuthRepositoryImpl repository;

  setUp(() {
    dataSource = MockAuthRemoteDataSource();
    storage = MockAppStorage();
    repository = AuthRepositoryImpl(dataSource, storage);
  });

  void stubLogin(Future<UserModel> Function() answer) {
    when(
      () => dataSource.login(
        identifier: any(named: 'identifier'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) => answer());
  }

  group('AuthRepositoryImpl.login', () {
    test('stores both tokens and returns the user on success', () async {
      stubLogin(
        () async => const UserModel(accessToken: 'a', refreshToken: 'r'),
      );

      final result = await repository.login(
        identifier: 'demo',
        password: 'secret',
      );

      expect(result.isRight(), isTrue);
      verify(() => storage.accessToken = 'a').called(1);
      verify(() => storage.refreshToken = 'r').called(1);
    });

    test('returns AuthFailure with EMPTY_ACCESS_TOKEN and stores nothing',
        () async {
      stubLogin(
        () async => const UserModel(accessToken: '', refreshToken: 'r'),
      );

      final result = await repository.login(
        identifier: 'demo',
        password: 'secret',
      );

      final failure = result.swap().getOrElse(() => const UnknownFailure(''));
      expect(failure, isA<AuthFailure>());
      expect(failure.errorCode, AuthErrorCodes.emptyAccessToken);
      verifyNever(() => storage.accessToken = any());
      verifyNever(() => storage.refreshToken = any());
    });

    test('maps datasource exceptions to a Left failure', () async {
      stubLogin(() async => throw Exception('boom'));

      final result = await repository.login(
        identifier: 'demo',
        password: 'secret',
      );

      final failure = result.swap().getOrElse(() => const UnknownFailure(''));
      expect(failure, isA<UnknownFailure>());
      verifyNever(() => storage.accessToken = any());
    });
  });

  group('AuthRepositoryImpl.logout', () {
    test('clears the stored session', () async {
      when(() => storage.logout()).thenAnswer((_) async {});

      await repository.logout();

      verify(() => storage.logout()).called(1);
    });
  });
}
