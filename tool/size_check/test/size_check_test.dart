import 'dart:io';

import 'package:test/test.dart';

import '../lib/size_check.dart';

void main() {
  group('parseAllowlist', () {
    test('reads entries and ignores blank lines and comments', () {
      final entries = parseAllowlist('''
# temporary exceptions
a/b.dart 412   # split in task 2

c/d.md 310
''');
      expect(entries.map((e) => e.path), ['a/b.dart', 'c/d.md']);
      expect(entries.map((e) => e.maxLines), [412, 310]);
    });

    test('rejects malformed lines', () {
      expect(() => parseAllowlist('only-a-path'), throwsFormatException);
      expect(() => parseAllowlist('a.dart notanumber'), throwsFormatException);
    });
  });

  group('evaluate', () {
    test('passes when every file is within the limit', () {
      expect(evaluate({'a.dart': 300, 'b.md': 10}, const []).ok, isTrue);
    });

    test('reports a file over the limit that has no exception', () {
      final report = evaluate({'a.dart': 301}, const []);
      expect(report.tooLong, {'a.dart': 301});
      expect(report.ok, isFalse);
    });

    test('accepts an allowlisted file at or below its recorded size', () {
      final report =
          evaluate({'a.dart': 400}, [const AllowlistEntry('a.dart', 400)]);
      expect(report.ok, isTrue);
    });

    test('fails when an allowlisted file grows', () {
      final report =
          evaluate({'a.dart': 401}, [const AllowlistEntry('a.dart', 400)]);
      expect(report.grown, {'a.dart': 401});
    });

    test('flags stale entries once the file fits or disappears', () {
      final report = evaluate(
        {'a.dart': 120},
        [
          const AllowlistEntry('a.dart', 400),
          const AllowlistEntry('gone.dart', 500)
        ],
      );
      expect(report.stale, ['a.dart', 'gone.dart']);
    });

    test('honours a custom limit', () {
      expect(evaluate({'a.dart': 251}, const [], limit: 250).tooLong,
          {'a.dart': 251});
    });
  });

  group('measure', () {
    late Directory root;

    void write(String path, int lines) {
      final file = File('${root.path}/$path')..createSync(recursive: true);
      file.writeAsStringSync(List.filled(lines, 'x').join('\n'));
    }

    setUp(() => root = Directory.systemTemp.createTempSync('size_check_test_'));
    tearDown(() => root.deleteSync(recursive: true));

    test('counts source, template and markdown files', () {
      write('lib/a.dart', 5);
      write('templates/b.dart.tmpl', 7);
      write('docs/guides/c.md', 9);
      expect(measure(root.path),
          {'lib/a.dart': 5, 'templates/b.dart.tmpl': 7, 'docs/guides/c.md': 9});
    });

    test(
        'skips generated files, build output, platform folders and working notes',
        () {
      write('lib/a.g.dart', 900);
      write('lib/di/injection.config.dart', 900);
      write('lib/l10n/app_localizations_en.dart', 900);
      write('lib/firebase_options_production.dart', 900);
      write('.dart_tool/x.dart', 900);
      write('build/y.dart', 900);
      write('apps/main_app/ios/z.dart', 900);
      write('docs/tasks/task.md', 900);
      write('docs/audit/report.md', 900);
      write('assets/data.json', 900);
      expect(measure(root.path), isEmpty);
    });
  });
}
