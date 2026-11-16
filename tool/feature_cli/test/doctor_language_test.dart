import 'dart:io';

import 'package:feature_cli/src/doctor.dart';
import 'package:feature_cli/src/doctor_language.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  late Directory root;

  void write(String relative, String content) {
    final file = File(p.join(root.path, relative));
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(content);
  }

  setUp(() =>
      root = Directory.systemTemp.createTempSync('doctor_language_test_'));
  tearDown(() => root.deleteSync(recursive: true));

  test('is ok when everything is English', () {
    write('lib/a.dart',
        '// Loads the items for the current user.\nconst x = 1;\n');
    final findings = checkLanguage(repoRoot: root.path);
    expect(findings.single.level, DoctorLevel.ok);
  });

  test(
      'reports Indonesian comments, messages and documentation with the file and line',
      () {
    write(
        'lib/a.dart', 'const a = 1;\n// Ini untuk menyimpan data yang baru.\n');
    write('docs/guides/g.md', '# Guide\n\nJangan hapus bagian ini.\n');
    final finding = checkLanguage(repoRoot: root.path).single;
    expect(finding.level, DoctorLevel.error);
    expect(finding.message, contains('lib/a.dart:2'));
    expect(finding.message, contains('docs/guides/g.md:3'));
  });

  test(
      'ignores l10n translation files, generated code, platform folders and working notes',
      () {
    write('packages/f/lib/l10n/f_id.arb',
        '{"title": "Tidak ada data yang tersedia"}');
    write('packages/f/lib/l10n/f_localizations_id.dart',
        "const s = 'Tidak ada data';");
    write('packages/f/lib/di/injection.config.dart', '// yang dan untuk');
    write('apps/main_app/ios/Runner/Info.plist.json', '{"a": "yang"}');
    write('docs/tasks/task.md', 'Tidak boleh');
    write('docs/audit/report.md', 'Tidak boleh');
    expect(checkLanguage(repoRoot: root.path).single.level, DoctorLevel.ok);
  });

  test('does not flag English words that look similar', () {
    write('lib/a.dart',
        '// The data is dangerous and done; operator == is overridden.\n');
    expect(checkLanguage(repoRoot: root.path).single.level, DoctorLevel.ok);
  });

  test('limits the number of reported lines and counts the rest', () {
    write('lib/a.dart', List.filled(15, '// yang').join('\n'));
    final message = checkLanguage(repoRoot: root.path).single.message;
    expect(message, contains('and 5 more'));
  });
}
