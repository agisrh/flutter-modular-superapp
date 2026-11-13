import 'package:core_api/core_api.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ApiResponse', () {
    test('parses standardized success and error envelopes', () {
      final err = ApiResponse.fromJson({
        'success': false,
        'code': 'VALIDATION_ERROR',
        'message': 'Login data is incomplete.',
        'errors': [
          {
            'field': 'username',
            'code': 'REQUIRED',
            'message': 'Username is required.',
          },
        ],
        'meta': {'requestId': 'req-1'},
      });

      expect(err.success, isFalse);
      expect(err.code, 'VALIDATION_ERROR');
      expect(err.message, 'Login data is incomplete.');
      expect(err.errors.length, 1);
      expect(err.errors.first.field, 'username');
      expect(err.meta?['requestId'], 'req-1');
    });

    test('unwrapMap extracts envelope data and preserves raw maps', () {
      expect(
        ApiResponse.unwrapMap({
          'success': true,
          'data': {'accessToken': 'abc'},
        }),
        {'accessToken': 'abc'},
      );
      expect(
        ApiResponse.unwrapMap({'accessToken': 'raw'}),
        {'accessToken': 'raw'},
      );
    });

    test('unwrapItems and unwrapPagination extract list payload and pagination',
        () {
      const payload = {
        'success': true,
        'data': {
          'items': [
            {'code': 'orders', 'enabled': true},
          ],
          'pagination': {
            'page': 2,
            'size': 20,
            'totalItems': 45,
            'totalPages': 3,
            'hasNext': true,
          },
        },
      };

      final items = ApiResponse.unwrapItems(payload);
      final pagination = ApiResponse.unwrapPagination(payload);

      expect(items, [
        {'code': 'orders', 'enabled': true},
      ]);
      expect(pagination?.page, 2);
      expect(pagination?.totalItems, 45);
      expect(pagination?.hasNext, isTrue);
    });
  });

  group('ErrorHandler', () {
    test('extracts envelope message and errorCode into Failure', () {
      final authResult = ErrorHandler.handle<void>(
        ServerResponseException(
          statusCode: 401,
          message: 'HTTP 401',
          data: const {
            'success': false,
            'code': 'INVALID_CREDENTIALS',
            'message': 'Username or password is incorrect.',
          },
        ),
      );
      final serverResult = ErrorHandler.handle<void>(
        ServerResponseException(
          statusCode: 500,
          message: 'HTTP 500',
          data: const {
            'success': false,
            'code': 'MODULE_SERVICE_UNAVAILABLE',
            'message': 'Failed to load the module list.',
          },
        ),
      );

      authResult.fold(
        (failure) {
          expect(failure, isA<AuthFailure>());
          expect(failure.statusCode, 401);
          expect(failure.errorCode, 'INVALID_CREDENTIALS');
          expect(failure.message, 'Username or password is incorrect.');
        },
        (_) => fail('Expected AuthFailure'),
      );

      serverResult.fold(
        (failure) {
          expect(failure, isA<ServerFailure>());
          expect(failure.statusCode, 500);
          expect(failure.errorCode, 'MODULE_SERVICE_UNAVAILABLE');
          expect(failure.message, 'Failed to load the module list.');
        },
        (_) => fail('Expected ServerFailure'),
      );
    });
  });
}

