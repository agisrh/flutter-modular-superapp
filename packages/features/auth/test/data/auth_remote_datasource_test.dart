import 'package:auth/src/config/auth_config.dart';
import 'package:auth/src/config/login_identifier.dart';
import 'package:auth/src/data/datasources/auth_remote_datasource.dart';
import 'package:auth/src/data/models/user_model.dart';
import 'package:core_api/core_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockCoreApiService extends Mock implements CoreApiService {}

void main() {
  setUpAll(() {
    registerFallbackValue(MethodRequest.POST);
  });

  group('UserModel', () {
    test('parses tokens from both standardized envelope and unwrapped map', () {
      final fromEnvelope = UserModel.fromJson({
        'success': true,
        'code': 'OK',
        'data': {
          'accessToken': 'env-access',
          'refreshToken': 'env-refresh',
        },
      });
      final fromFlat = UserModel.fromJson({
        'accessToken': 'flat-access',
        'refreshToken': 'flat-refresh',
      });

      expect(fromEnvelope.accessToken, 'env-access');
      expect(fromEnvelope.refreshToken, 'env-refresh');
      expect(fromFlat.accessToken, 'flat-access');
      expect(fromFlat.refreshToken, 'flat-refresh');
    });
  });

  group('AuthRemoteDataSourceImpl', () {
    test('calls api/v1/auth/login and unwraps standardized envelope', () async {
      final apiService = _MockCoreApiService();
      final dataSource = AuthRemoteDataSourceImpl(
        apiService,
        AuthConfig()..identifier = LoginIdentifier.username,
      );

      when(
        () => apiService.call(
          'api/v1/auth/login',
          method: MethodRequest.POST,
          logRequestUrl: false,
          logRequestHeader: false,
          logRequestBody: false,
          logResponseBody: true,
          request: {'username': 'demo', 'password': 'secret'},
        ),
      ).thenAnswer(
        (_) async => Response<dynamic>(
          requestOptions: RequestOptions(path: 'api/v1/auth/login'),
          statusCode: 200,
          data: {
            'success': true,
            'code': 'OK',
            'data': {
              'accessToken': 'demo-access-1',
              'refreshToken': 'demo-refresh-1',
            },
          },
        ),
      );

      final user = await dataSource.login(
        identifier: 'demo',
        password: 'secret',
      );

      expect(user.accessToken, 'demo-access-1');
      expect(user.refreshToken, 'demo-refresh-1');
    });

    test('sends the identifier under the configured request key', () async {
      final apiService = _MockCoreApiService();
      final config = AuthConfig()..identifier = LoginIdentifier.email;
      final dataSource = AuthRemoteDataSourceImpl(apiService, config);

      when(
        () => apiService.call(
          any(),
          method: any(named: 'method'),
          logRequestUrl: any(named: 'logRequestUrl'),
          logRequestHeader: any(named: 'logRequestHeader'),
          logRequestBody: any(named: 'logRequestBody'),
          logResponseBody: any(named: 'logResponseBody'),
          request: {'email': 'ops@example.test', 'password': 'secret'},
        ),
      ).thenAnswer(
        (_) async => Response<dynamic>(
          requestOptions: RequestOptions(path: 'api/v1/auth/login'),
          statusCode: 200,
          data: {
            'data': {'accessToken': 'a', 'refreshToken': 'r'},
          },
        ),
      );

      final user = await dataSource.login(
        identifier: 'ops@example.test',
        password: 'secret',
      );

      expect(user.accessToken, 'a');
    });
  });
}
