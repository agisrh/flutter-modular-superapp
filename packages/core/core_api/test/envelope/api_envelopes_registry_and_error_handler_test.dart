import 'package:core_api/core_api.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() {
    ApiEnvelopes.reset();
  });
  group('ApiEnvelopes registry & delegation', () {
    test('defaults to StandardEnvelope and switches via use()', () {
      expect(ApiEnvelopes.current, isA<StandardEnvelope>());

      ApiEnvelopes.use(const RawEnvelope());
      expect(ApiEnvelopes.current, isA<RawEnvelope>());

      ApiEnvelopes.reset();
      expect(ApiEnvelopes.current, isA<StandardEnvelope>());
    });

    test('ApiResponse methods delegate to active envelope', () {
      ApiEnvelopes.use(const RawEnvelope());

      const rawData = {'userId': 'raw-123'};
      expect(ApiResponse.unwrapMap(rawData), {'userId': 'raw-123'});

      const rawItems = [
        {'code': 'raw_item'},
      ];
      expect(ApiResponse.unwrapItems(rawItems).length, 1);

      ApiEnvelopes.use(const StandardEnvelope());
      const standardEnvelope = {
        'success': true,
        'data': {'userId': 'std-123'},
      };
      expect(ApiResponse.unwrapMap(standardEnvelope), {'userId': 'std-123'});
    });
  });
  group('ErrorHandler with envelope adapters', () {
    test('handles errors with StandardEnvelope', () {
      ApiEnvelopes.use(const StandardEnvelope());

      final res = ErrorHandler.handle<void>(
        ServerResponseException(
          statusCode: 401,
          message: 'Default 401',
          data: const {
            'success': false,
            'code': 'SESSION_EXPIRED',
            'message': 'Your session has expired.',
          },
        ),
      );

      res.fold((failure) {
        expect(failure, isA<AuthFailure>());
        expect(failure.statusCode, 401);
        expect(failure.errorCode, 'SESSION_EXPIRED');
        expect(failure.message, 'Your session has expired.');
      }, (_) => fail('Expected AuthFailure'));
    });

    test('handles errors with RawEnvelope', () {
      ApiEnvelopes.use(const RawEnvelope());

      final res = ErrorHandler.handle<void>(
        ServerResponseException(
          statusCode: 500,
          message: 'Server error',
          data: const {
            'code': 'DATABASE_DOWN',
            'message': 'Cannot connect to database.',
          },
        ),
      );

      res.fold((failure) {
        expect(failure, isA<ServerFailure>());
        expect(failure.statusCode, 500);
        expect(failure.errorCode, 'DATABASE_DOWN');
        expect(failure.message, 'Cannot connect to database.');
      }, (_) => fail('Expected ServerFailure'));
    });
  });
}
