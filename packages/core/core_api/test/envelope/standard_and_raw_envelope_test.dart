import 'package:core_api/core_api.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() {
    ApiEnvelopes.reset();
  });
  group('StandardEnvelope', () {
    const envelope = StandardEnvelope();

    test('parses success envelope correctly', () {
      const body = {
        'success': true,
        'code': 'OK',
        'message': 'Data retrieved.',
        'data': {'id': '123', 'name': 'Container A'},
      };

      expect(envelope.isSuccess(body), isTrue);
      expect(envelope.isSuccess(body, statusCode: 200), isTrue);
      expect(envelope.message(body), 'Data retrieved.');
      expect(envelope.errorCode(body), 'OK');
      expect(envelope.data(body), {'id': '123', 'name': 'Container A'});
      expect(envelope.fieldErrors(body), isEmpty);
    });

    test('parses failure envelope and validation errors', () {
      const body = {
        'success': false,
        'code': 'VALIDATION_ERROR',
        'message': 'Form invalid.',
        'errors': [
          {
            'field': 'email',
            'code': 'INVALID_EMAIL',
            'message': 'Email format wrong.',
          },
        ],
      };

      expect(envelope.isSuccess(body), isFalse);
      expect(envelope.isSuccess(body, statusCode: 400), isFalse);
      expect(envelope.message(body), 'Form invalid.');
      expect(envelope.errorCode(body), 'VALIDATION_ERROR');
      final errors = envelope.fieldErrors(body);
      expect(errors.length, 1);
      expect(errors.first.field, 'email');
      expect(errors.first.code, 'INVALID_EMAIL');
      expect(errors.first.message, 'Email format wrong.');
    });

    test('handles empty list and list extraction', () {
      const emptyPayload = {
        'success': true,
        'data': {'items': <dynamic>[]},
      };
      expect(envelope.items(emptyPayload), isEmpty);

      const itemsPayload = {
        'success': true,
        'data': {
          'items': [
            {'code': 'orders'},
            {'code': 'reports'},
          ],
        },
      };
      final items = envelope.items(itemsPayload);
      expect(items.length, 2);
      expect(items.first['code'], 'orders');

      // Fallback to 'modules' key
      const modulesPayload = {
        'success': true,
        'data': {
          'modules': [
            {'code': 'demo'},
          ],
        },
      };
      expect(envelope.items(modulesPayload).length, 1);

      // Direct list in data
      const directListPayload = {
        'success': true,
        'data': [
          {'code': 'direct'},
        ],
      };
      expect(envelope.items(directListPayload).length, 1);
    });

    test('extracts pagination metadata', () {
      const withPagination = {
        'success': true,
        'data': {
          'items': <dynamic>[],
          'pagination': {
            'page': 3,
            'size': 10,
            'totalItems': 30,
            'totalPages': 3,
            'hasNext': false,
          },
        },
      };

      final pagination = envelope.pagination(withPagination);
      expect(pagination, isNotNull);
      expect(pagination!.page, 3);
      expect(pagination.size, 10);
      expect(pagination.totalItems, 30);
      expect(pagination.totalPages, 3);
      expect(pagination.hasNext, isFalse);

      const withoutPagination = {
        'success': true,
        'data': {'items': <dynamic>[]},
      };
      expect(envelope.pagination(withoutPagination), isNull);
    });

    test('handles invalid, primitive, and null bodies gracefully', () {
      expect(envelope.isSuccess(null), isFalse);
      expect(envelope.isSuccess('not-a-map'), isFalse);
      expect(envelope.isSuccess(123), isFalse);
      expect(envelope.isSuccess(null, statusCode: 200), isTrue);

      expect(envelope.data(null), isNull);
      expect(envelope.data('plain-text'), 'plain-text');
      expect(envelope.items(null), isEmpty);
      expect(envelope.items('string'), isEmpty);
      expect(envelope.pagination(null), isNull);
      expect(envelope.pagination(42), isNull);
      expect(envelope.message(null), isNull);
      expect(envelope.errorCode(null), isNull);
      expect(envelope.fieldErrors(null), isEmpty);
    });
  });
  group('RawEnvelope', () {
    const envelope = RawEnvelope();

    test('parses success responses using HTTP status code', () {
      const body = {'id': 'usr-001', 'username': 'operator1'};

      expect(envelope.isSuccess(body, statusCode: 200), isTrue);
      expect(envelope.isSuccess(body, statusCode: 204), isTrue);
      expect(envelope.data(body), body);
      expect(envelope.message(body), isNull);
      expect(envelope.errorCode(body), isNull);
      expect(envelope.fieldErrors(body), isEmpty);
    });

    test('parses failure response and error attributes', () {
      const errorBody = {
        'code': 'UNAUTHORIZED',
        'message': 'Token expired.',
        'errors': [
          {
            'field': 'token',
            'code': 'EXPIRED',
            'message': 'The token has expired.',
          },
        ],
      };

      expect(envelope.isSuccess(errorBody, statusCode: 401), isFalse);
      expect(envelope.message(errorBody), 'Token expired.');
      expect(envelope.errorCode(errorBody), 'UNAUTHORIZED');
      final errors = envelope.fieldErrors(errorBody);
      expect(errors.length, 1);
      expect(errors.first.field, 'token');
      expect(errors.first.message, 'The token has expired.');
    });

    test('extracts errorCode ignoring numeric HTTP status in status key', () {
      // Numeric status must not be treated as errorCode
      expect(envelope.errorCode({'status': 500}), isNull);
      expect(
        envelope.errorCode({'status': 404, 'message': 'Not found'}),
        isNull,
      );

      // String status should be extracted
      expect(
        envelope.errorCode({'status': 'MODULE_UNAVAILABLE'}),
        'MODULE_UNAVAILABLE',
      );

      // code or errorCode key accepts num or string
      expect(envelope.errorCode({'code': 'FAIL'}), 'FAIL');
      expect(envelope.errorCode({'code': 5001}), '5001');
      expect(envelope.errorCode({'errorCode': 'CUSTOM_ERR'}), 'CUSTOM_ERR');
      expect(envelope.errorCode({'errorCode': 4002}), '4002');
    });

    test('extracts items from list or items map', () {
      const directList = [
        {'id': 1},
        {'id': 2},
      ];
      expect(envelope.items(directList).length, 2);

      const mapWithItems = {
        'items': [
          {'id': 10},
        ],
      };
      expect(envelope.items(mapWithItems).length, 1);

      expect(envelope.items(<dynamic>[]), isEmpty);
      expect(envelope.items({'items': <dynamic>[]}), isEmpty);
    });

    test('extracts pagination when present', () {
      const bodyWithPagination = {
        'items': <dynamic>[],
        'pagination': {
          'page': 1,
          'size': 25,
          'totalItems': 100,
          'totalPages': 4,
          'hasNext': true,
        },
      };

      final pagination = envelope.pagination(bodyWithPagination);
      expect(pagination, isNotNull);
      expect(pagination!.page, 1);
      expect(pagination.hasNext, isTrue);

      expect(envelope.pagination({'items': <dynamic>[]}), isNull);
    });

    test('handles invalid, primitive, and null bodies gracefully', () {
      expect(envelope.isSuccess(null, statusCode: 500), isFalse);
      expect(envelope.isSuccess(null, statusCode: 200), isTrue);
      expect(envelope.data('raw-string'), 'raw-string');
      expect(envelope.data(null), isNull);
      expect(envelope.items(null), isEmpty);
      expect(envelope.items('not-list'), isEmpty);
      expect(envelope.pagination(null), isNull);
      expect(envelope.message(null), isNull);
      expect(envelope.errorCode(null), isNull);
      expect(envelope.fieldErrors(null), isEmpty);
    });
  });
}
