import 'package:auth/auth.dart';
import 'package:auth/src/data/datasources/auth_remote_datasource.dart';
import 'package:core_storage/core_storage.dart';
import 'package:mocktail/mocktail.dart';

/// [MockAuthRepository] - Mock for testing auth-specific logic.
/// Lives inside the auth package so it gets removed when auth is removed.
class MockAuthRepository extends Mock implements AuthRepository {}

/// [MockLoginUseCase] - Mock for testing login feature logic.
class MockLoginUseCase extends Mock implements LoginUseCase {}

/// [MockAuthRemoteDataSource] - Mock for the login network contract.
class MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource {}

/// [MockAppStorage] - Mock for token persistence.
class MockAppStorage extends Mock implements AppStorage {}
