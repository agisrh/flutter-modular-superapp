import 'dart:io';

import 'package:setup/setup.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  late Directory dir;
  late Repo repo;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('preflight_');
    repo = Repo(dir.path);
  });
  tearDown(() => dir.deleteSync(recursive: true));

  PreflightCheck find(List<PreflightCheck> checks, String name) =>
      checks.firstWhere((c) => c.name.contains(name));

  test('everything installed on macOS is reported ok', () async {
    final checks = await Preflight(
      FakeCommands(outputs: {'xcodebuild -version': 'Xcode 16'}),
      isMacOS: true,
    ).run(repo);

    expect(checks.every((c) => c.ok), isTrue);
    expect(checks.any((c) => c.name == 'Xcode'), isTrue);
    expect(checks.any((c) => c.name == 'CocoaPods'), isTrue);
  });

  test('Xcode and CocoaPods are only checked on macOS', () async {
    final checks = await Preflight(FakeCommands(), isMacOS: false).run(repo);
    expect(checks.any((c) => c.name == 'Xcode'), isFalse);
    expect(checks.any((c) => c.name == 'CocoaPods'), isFalse);
  });

  test('a missing tool comes with what to do', () async {
    final checks = await Preflight(
      FakeCommands(installed: {'git'}),
      isMacOS: true,
    ).run(repo);

    final flutter = find(checks, 'Flutter SDK');
    expect(flutter.ok, isFalse);
    expect(flutter.fix, contains('FVM'));
    expect(find(checks, 'Xcode').ok, isFalse);
    expect(find(checks, 'CocoaPods').fix, contains('brew install cocoapods'));
  });

  test('the project SDK counts even when flutter is not on the path', () async {
    Directory('${dir.path}/apps/main_app/.fvm/flutter_sdk')
        .createSync(recursive: true);
    final checks = await Preflight(
      FakeCommands(installed: {'git', 'fvm'}),
      isMacOS: false,
    ).run(repo);
    expect(find(checks, 'Flutter SDK').ok, isTrue);
  });

  test('optional tools are shown as hints and the report is readable',
      () async {
    final checks = await Preflight(
      FakeCommands(installed: {'git', 'flutter'}),
      isMacOS: false,
    ).run(repo);

    final text = Preflight.format(checks);
    expect(find(checks, 'FVM').optional, isTrue);
    expect(text, contains('optional FVM'));
    expect(text, contains('ok       Git'));
    expect(text, isNot(contains('MISSING')));
  });
}
