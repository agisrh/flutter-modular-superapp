import 'dart:async';

import 'package:core_storage/src/app_storage.dart';
import 'package:core_storage/src/local_storage_provider.dart';
import 'package:flutter_test/flutter_test.dart';

/// An in-memory provider; [failWrites] and [failReads] simulate a broken keystore.
class _MemoryProvider implements LocalStorageProvider {
  final values = <String, dynamic>{};
  final writes = <String>[];
  bool failWrites = false;
  bool failReads = false;
  Completer<void>? holdWrites;
  bool failDeletes = false;

  @override
  Future<void> init() async {}

  @override
  dynamic get(String key) {
    if (failReads)
      return Future<dynamic>.error(StateError('keystore unreadable'));
    return Future<dynamic>.value(values[key]);
  }

  @override
  Future<void> put(String key, dynamic value) async {
    if (holdWrites != null) await holdWrites!.future;
    if (failWrites) throw StateError('keystore write failed');
    writes.add(key);
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    if (failDeletes) throw StateError('keystore delete failed');
    values.remove(key);
  }

  @override
  Future<void> clear() async => values.clear();
}

/// The hive side is read synchronously.
class _HiveMemory extends _MemoryProvider {
  @override
  dynamic get(String key) => values[key];
}

void main() {
  late _HiveMemory hive;
  late _MemoryProvider secure;
  late AppStorageImpl storage;

  setUp(() {
    hive = _HiveMemory();
    secure = _MemoryProvider();
    storage = AppStorageImpl(hive, secure);
  });

  group('tokens', () {
    test('are readable at once and persisted afterwards', () async {
      storage.accessToken = 'access-1';
      storage.refreshToken = 'refresh-1';

      expect(storage.accessToken, 'access-1');
      expect(storage.refreshToken, 'refresh-1');

      await storage.pendingSecureWrites;
      expect(secure.values['accessToken'], 'access-1');
      expect(secure.values['refreshToken'], 'refresh-1');
    });

    test('are written in the order they were set', () async {
      storage.accessToken = 'a';
      storage.refreshToken = 'r';
      storage.accessToken = 'a2';

      await storage.pendingSecureWrites;
      expect(secure.writes, ['accessToken', 'refreshToken', 'accessToken']);
      expect(secure.values['accessToken'], 'a2');
    });

    test('stay available in memory when the keystore write fails', () async {
      secure.failWrites = true;

      storage.accessToken = 'access-1';
      await storage.pendingSecureWrites;

      expect(storage.accessToken, 'access-1');
      expect(secure.values, isEmpty);
    });

    test('a failed write does not block the next one', () async {
      secure.failWrites = true;
      storage.accessToken = 'lost';
      await storage.pendingSecureWrites;

      secure.failWrites = false;
      storage.accessToken = 'kept';
      await storage.pendingSecureWrites;

      expect(secure.values['accessToken'], 'kept');
    });
  });

  group('init', () {
    test('loads a stored session into memory', () async {
      secure.values['accessToken'] = 'stored-access';
      secure.values['refreshToken'] = 'stored-refresh';

      await storage.init();

      expect(storage.accessToken, 'stored-access');
      expect(storage.refreshToken, 'stored-refresh');
    });

    test(
        'starts signed out instead of crashing when the keystore is unreadable',
        () async {
      secure.values['accessToken'] = 'stored-access';
      secure.failReads = true;

      await expectLater(storage.init(), completes);

      expect(storage.accessToken, '');
      expect(storage.refreshToken, '');
      await storage.pendingSecureWrites;
      expect(secure.values, isEmpty);
    });
  });

  group('logout', () {
    test('clears memory and the keystore', () async {
      storage.accessToken = 'a';
      storage.refreshToken = 'r';
      await storage.pendingSecureWrites;

      await storage.logout();

      expect(storage.accessToken, '');
      expect(storage.refreshToken, '');
      expect(secure.values, isEmpty);
    });

    test('reports a keystore failure but still signs out in memory', () async {
      storage.accessToken = 'a';
      await storage.pendingSecureWrites;
      secure.failDeletes = true;

      await expectLater(storage.logout(), throwsStateError);

      expect(storage.accessToken, '');
    });

    test('is not undone by a write that was still in flight', () async {
      secure.holdWrites = Completer<void>();
      storage.accessToken = 'late';

      final loggedOut = storage.logout();
      secure.holdWrites!.complete();
      await loggedOut;

      expect(storage.accessToken, '');
      expect(secure.values, isEmpty);
    });
  });

  group('settings', () {
    test('have defaults', () {
      expect(storage.language, 'id');
      expect(storage.themeMode, 'system');
      expect(storage.fcmToken, '');
      expect(storage.hasSeenOnboarding, isFalse);
    });

    test('are stored in the plain provider', () {
      storage.language = 'en';
      storage.themeMode = 'dark';
      storage.hasSeenOnboarding = true;

      expect(hive.values['language'], 'en');
      expect(storage.themeMode, 'dark');
      expect(storage.hasSeenOnboarding, isTrue);
    });
  });
}
