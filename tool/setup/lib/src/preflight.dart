import 'dart:io';

import 'command_runner.dart';
import 'repo.dart';
import 'ui/ansi.dart';

/// One tool the project needs and what to do when it is missing.
class PreflightCheck {
  const PreflightCheck(this.name, this.ok,
      {this.fix = '', this.optional = false});

  final String name;
  final bool ok;
  final String fix;

  /// A missing optional tool is shown as a hint, not as a problem.
  final bool optional;
}

/// Looks for the tools a new project needs before the wizard asks anything, so a missing one is found now and not in the
/// middle of the first build. It only reports; nothing is installed and nothing stops the wizard.
class Preflight {
  const Preflight(this.commands, {this.isMacOS});

  final CommandRunner commands;

  /// Overrides the operating system, for tests.
  final bool? isMacOS;

  Future<List<PreflightCheck>> run(Repo repo) async {
    final macOS = isMacOS ?? Platform.isMacOS;
    final hasFvm = await commands.exists('fvm');
    final hasFlutter = await commands.exists('flutter');
    final projectSdk = repo.exists('apps/main_app/.fvm/flutter_sdk');

    return [
      PreflightCheck('Git', await commands.exists('git'),
          fix: 'install it from https://git-scm.com'),
      PreflightCheck('FVM (Flutter version manager)', hasFvm,
          fix: 'dart pub global activate fvm', optional: hasFlutter),
      PreflightCheck(
        'Flutter SDK for this project',
        projectSdk || hasFlutter,
        fix: hasFvm
            ? 'cd apps/main_app && fvm install (the wizard can do it for you at the end)'
            : 'install FVM first, then run fvm install in apps/main_app',
      ),
      PreflightCheck(
          'Java (JDK) for Android builds', await commands.exists('java'),
          fix: 'install a JDK 17 or Android Studio', optional: true),
      if (macOS) ...[
        PreflightCheck(
            'Xcode', await commands.output('xcodebuild', ['-version']) != null,
            fix: 'install Xcode from the App Store and open it once'),
        PreflightCheck('CocoaPods', await commands.exists('pod'),
            fix: 'brew install cocoapods'),
      ],
    ];
  }

  /// A short, readable summary of the checks.
  static String format(List<PreflightCheck> checks,
      {Ansi ansi = const Ansi(colors: false)}) {
    final lines = [
      for (final c in checks)
        ansi.colors
            ? c.ok
                ? '  ${ansi.green('✔')} ${c.name}'
                : c.optional
                    ? '  ${ansi.gray('○')} ${c.name} ${ansi.dim('(optional) ${c.fix}')}'
                    : '  ${ansi.red('✖')} ${c.name} ${ansi.yellow(c.fix)}'
            : c.ok
                ? '  ok       ${c.name}'
                : c.optional
                    ? '  optional ${c.name}: ${c.fix}'
                    : '  MISSING  ${c.name}: ${c.fix}',
    ];
    return '${ansi.bold('Checking your computer')}\n${lines.join('\n')}';
  }
}
