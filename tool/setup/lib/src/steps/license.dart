import '../answers.dart';
import '../repo.dart';
import 'step.dart';

/// Gives the new project its own license and an empty changelog instead of the template's.
///
/// The template ships an MIT license in its author's name and a changelog of the template itself. Neither describes a new
/// project, and company code usually must not carry someone else's MIT license.
class LicenseStep implements SetupStep {
  const LicenseStep({this.year});

  /// The copyright year; the current year when null.
  final int? year;

  static const licensePath = 'LICENSE';
  static const changelogPath = 'CHANGELOG.md';
  static const readmePath = 'README.md';

  @override
  String get name => 'License and changelog';

  @override
  void apply(Repo repo, SetupAnswers a, SetupReport report) {
    if (a.license == LicenseKind.keep) return;

    final y = year ?? DateTime.now().year;
    switch (a.license) {
      case LicenseKind.proprietary:
        repo.write(licensePath, _proprietary(y, a.licenseHolder));
        report.changes.add(
            'License: proprietary, copyright $y ${a.licenseHolder}. Have your company confirm the wording.');
      case LicenseKind.mit:
        repo.write(licensePath, _mit(y, a.licenseHolder));
        report.changes.add('License: MIT, copyright $y ${a.licenseHolder}.');
      case LicenseKind.none:
        repo.delete(licensePath);
        report.changes.add(
            'License: removed the template license. Add one before you share the code.');
      case LicenseKind.keep:
        return;
    }
    repo.write(changelogPath, _changelog);
    _updateReadme(repo, a, y);
    report.changes.add('Changelog: reset to an empty Unreleased section.');
  }

  void _updateReadme(Repo repo, SetupAnswers a, int y) {
    if (!repo.exists(readmePath)) return;
    final sentence = switch (a.license) {
      LicenseKind.proprietary =>
        'See [CHANGELOG.md](CHANGELOG.md) for release notes. Copyright (c) $y ${a.licenseHolder}. All rights reserved; see [LICENSE](LICENSE).',
      LicenseKind.mit =>
        'See [CHANGELOG.md](CHANGELOG.md) for release notes. Released under the [MIT License](LICENSE).',
      _ => 'See [CHANGELOG.md](CHANGELOG.md) for release notes.',
    };
    final section = RegExp(r'## Changelog and license\n\n[^\n]*\n')
        .stringMatch(repo.read(readmePath));
    if (section == null) return;
    repo.replace(readmePath, [
      (section, '## Changelog and license\n\n$sentence\n'),
    ]);
  }

  static const _changelog = '''# Changelog

All notable changes to this project are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]
''';

  static String _proprietary(int year, String holder) =>
      '''Copyright (c) $year $holder. All rights reserved.

This software and its source code are proprietary and confidential. No part of it may be
used, copied, modified, merged, published, distributed, sublicensed or sold without the
prior written permission of $holder.
''';

  static String _mit(int year, String holder) => '''MIT License

Copyright (c) $year $holder

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
''';
}
