import 'package:core_api/src/interceptors/auth_interceptor.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('isAuthEndpointPath', () {
    test('matches the authentication endpoints', () {
      expect(isAuthEndpointPath('api/v1/auth/login'), isTrue);
      expect(isAuthEndpointPath('/api/v1/auth/authenticate'), isTrue);
      expect(isAuthEndpointPath('api/v1/auth/refresh-token'), isTrue);
    });

    test('ignores query strings, fragments and trailing slashes', () {
      expect(isAuthEndpointPath('api/v1/auth/login?remember=1'), isTrue);
      expect(isAuthEndpointPath('api/v1/auth/login/'), isTrue);
      expect(isAuthEndpointPath('api/v1/auth/login#x'), isTrue);
    });

    test('handles absolute URLs', () {
      expect(isAuthEndpointPath('https://auth.example.test/api/v1/auth/login'),
          isTrue);
    });

    test('does not match paths that merely contain an auth word', () {
      expect(isAuthEndpointPath('api/v1/audit/login-history'), isFalse);
      expect(isAuthEndpointPath('api/v1/login/settings'), isFalse);
      expect(isAuthEndpointPath('api/v1/users/authenticated'), isFalse);
      expect(isAuthEndpointPath('api/v1/modules'), isFalse);
      expect(isAuthEndpointPath(''), isFalse);
    });

    test('treats the configured refresh endpoint as an auth endpoint', () {
      expect(
          isAuthEndpointPath('api/v1/auth/refresh',
              refreshEndpoint: 'api/v1/auth/refresh'),
          isTrue);
      expect(
          isAuthEndpointPath('/api/v1/auth/refresh?x=1',
              refreshEndpoint: 'api/v1/auth/refresh'),
          isTrue);
      expect(
          isAuthEndpointPath('api/v1/reports/refresh',
              refreshEndpoint: 'api/v1/auth/refresh'),
          isFalse);
      expect(isAuthEndpointPath('api/v1/auth/refresh'), isFalse);
    });

    test('is case insensitive on the last segment', () {
      expect(isAuthEndpointPath('api/v1/auth/Login'), isTrue);
    });
  });
}
