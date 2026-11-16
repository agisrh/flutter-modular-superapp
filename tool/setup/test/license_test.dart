import 'dart:io';

import 'package:setup/setup.dart';
import 'package:test/test.dart';

import 'support.dart';

SetupAnswers _answers(LicenseKind license, {String holder = 'Acme Corp'}) =>
    SetupAnswers(
      appName: 'Acme Ops',
      packageName: 'acme_ops',
      orgId: 'com.acme',
      uiKit: UiKit.tecta,
      envelope: EnvelopePreset.standard,
      loginIdentifier: LoginIdentifierKind.username,
      firebase: FirebaseMode.later,
      demoMode: true,
      baseUrls: const {
        'development': 'https://dev.acme.test',
        'staging': 'https://stg.acme.test',
        'production': 'https://api.acme.test',
      },
      license: license,
      licenseHolder: holder,
    );

void main() {
  late Directory dir;
  late Repo repo;

  setUp(() {
    dir = copyRepo();
    repo = Repo(dir.path);
  });
  tearDown(() => dir.deleteSync(recursive: true));

  void apply(SetupAnswers a) =>
      const LicenseStep(year: 2030).apply(repo, a, SetupReport());

  test('proprietary replaces the license and resets the changelog', () {
    apply(_answers(LicenseKind.proprietary));

    final license = repo.read('LICENSE');
    expect(license,
        contains('Copyright (c) 2030 Acme Corp. All rights reserved.'));
    expect(license, isNot(contains('MIT')));
    expect(repo.read('CHANGELOG.md'), contains('## [Unreleased]'));
    expect(repo.read('CHANGELOG.md'), isNot(contains('0.1.0')));
    expect(
        repo.read('README.md'),
        contains(
            'Copyright (c) 2030 Acme Corp. All rights reserved; see [LICENSE](LICENSE).'));
    expect(repo.read('README.md'), isNot(contains('Released under the [MIT')));
  });

  test('mit names the holder and keeps the README sentence', () {
    apply(_answers(LicenseKind.mit, holder: 'Jane Doe'));

    expect(repo.read('LICENSE'), contains('MIT License'));
    expect(repo.read('LICENSE'), contains('Copyright (c) 2030 Jane Doe'));
    expect(repo.read('LICENSE'), isNot(contains('Agis')));
    expect(repo.read('README.md'),
        contains('Released under the [MIT License](LICENSE).'));
  });

  test('none removes the license file and the README claim', () {
    apply(_answers(LicenseKind.none));

    expect(repo.exists('LICENSE'), isFalse);
    expect(repo.read('README.md'), isNot(contains('MIT License')));
    expect(repo.read('README.md'),
        contains('See [CHANGELOG.md](CHANGELOG.md) for release notes.'));
  });

  test('keep leaves every file as it is', () {
    final license = repo.read('LICENSE');
    final changelog = repo.read('CHANGELOG.md');
    final readme = repo.read('README.md');

    apply(_answers(LicenseKind.keep));

    expect(repo.read('LICENSE'), license);
    expect(repo.read('CHANGELOG.md'), changelog);
    expect(repo.read('README.md'), readme);
  });

  test('a README without the section is left alone', () {
    repo.write('README.md', '# My app\n\nNothing about licenses here.\n');
    apply(_answers(LicenseKind.proprietary));
    expect(
        repo.read('README.md'), '# My app\n\nNothing about licenses here.\n');
  });
}
