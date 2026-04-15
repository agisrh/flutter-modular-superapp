import 'package:auth/auth.dart';
import 'package:mocktail/mocktail.dart';

/// [MockAuthRepository] - Mock for testing auth-specific logic.
/// Lives inside the auth package so it gets removed when auth is removed.
class MockAuthRepository extends Mock implements AuthRepository {}

/// [MockLoginUseCase] - Mock for testing login feature logic.
class MockLoginUseCase extends Mock implements LoginUseCase {}
