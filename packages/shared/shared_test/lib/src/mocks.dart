import 'package:core_api/core_api.dart';
import 'package:core_storage/core_storage.dart';
import 'package:mocktail/mocktail.dart';

/// [MockAppStorage] provides a mocked implementation for persistent storage tests.
class MockAppStorage extends Mock implements AppStorage {}

/// [MockCoreApiService] provides a mocked implementation for API networking tests.
class MockCoreApiService extends Mock implements CoreApiService {}
