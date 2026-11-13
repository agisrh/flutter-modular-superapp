import 'dart:async';
import 'dart:typed_data';

import 'package:core_api/core_api.dart';
import 'package:core_storage/core_storage.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

typedef RequestHandler = Future<ResponseBody> Function(RequestOptions options);

class FakeHttpClientAdapter implements HttpClientAdapter {
  FakeHttpClientAdapter(this.handler);

  final RequestHandler handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

class FakeAppStorage implements AppStorage {
  @override
  String accessToken = '';

  @override
  String refreshToken = '';

  @override
  String language = 'id';

  @override
  String fcmToken = '';

  @override
  String themeMode = 'system';

  @override
  bool hasSeenOnboarding = true;

  bool loggedOut = false;

  @override
  Future<void> init() async {}

  @override
  Future<void> logout() async {
    loggedOut = true;
    accessToken = '';
    refreshToken = '';
  }
}

void main() {
  group('AuthScheme', () {
    test('BearerScheme applies Authorization: Bearer <token>', () {
      const scheme = BearerScheme();
      final options = RequestOptions(path: '/test');

      scheme.apply(options, 'my-token');
      expect(options.headers['Authorization'], 'Bearer my-token');
    });

    test('BearerScheme does not attach header when token is empty', () {
      const scheme = BearerScheme();
      final options = RequestOptions(path: '/test');

      scheme.apply(options, '');
      expect(options.headers.containsKey('Authorization'), isFalse);
    });

    test('HeaderScheme applies custom header without prefix', () {
      const scheme = HeaderScheme('X-Auth-Token');
      final options = RequestOptions(path: '/test');

      scheme.apply(options, 'secret-123');
      expect(options.headers['X-Auth-Token'], 'secret-123');
    });

    test('HeaderScheme applies custom header with prefix', () {
      const scheme = HeaderScheme('Authorization', prefix: 'Token');
      final options = RequestOptions(path: '/test');

      scheme.apply(options, 'abc');
      expect(options.headers['Authorization'], 'Token abc');
    });

    test('HeaderScheme does not attach header when token is empty', () {
      const scheme = HeaderScheme('X-Auth-Token', prefix: 'Bearer');
      final options = RequestOptions(path: '/test');

      scheme.apply(options, '');
      expect(options.headers.containsKey('X-Auth-Token'), isFalse);
    });
  });
  group('TokenSource', () {
    test('StaticTokenSource returns configured value', () {
      const source = StaticTokenSource('static-token-123');
      expect(source.current, 'static-token-123');
    });

    test('SessionTokenSource reads accessToken from AppStorage', () {
      final storage = FakeAppStorage()..accessToken = 'storage-token-456';
      final source = SessionTokenSource(storage);
      expect(source.current, 'storage-token-456');

      storage.accessToken = 'updated-token';
      expect(source.current, 'updated-token');
    });
  });
}
