import 'dart:io';
import 'package:feature_cli/feature_cli.dart';
import 'package:feature_cli/src/cli_options.dart';
import 'package:feature_cli/src/usage.dart';
import 'package:path/path.dart' as p;

void main(List<String> args) {
  if (args.isEmpty) {
    printUsage();
    exit(1);
  }

  final command = args[0];
  final restArgs = args.sublist(1);

  String? repoRootOverride;
  final filteredArgs = <String>[];
  for (final arg in restArgs) {
    if (arg.startsWith('--repo-root=')) {
      repoRootOverride = arg.substring('--repo-root='.length);
    } else {
      filteredArgs.add(arg);
    }
  }

  final repoRoot = repoRootOverride ?? _findRepoRoot();
  if (command == 'doctor') {
    _handleDoctor(repoRoot);
    return;
  }
  final scaffolder = FeatureScaffolder(repoRoot: repoRoot);

  if (command == 'add') {
    _handleAdd(scaffolder, filteredArgs);
  } else if (command == 'remove') {
    _handleRemove(scaffolder, filteredArgs);
  } else {
    stderr.writeln('Error: Unknown command "$command".');
    printUsage();
    exit(1);
  }
}

void _handleDoctor(String repoRoot) {
  final findings = Doctor(repoRoot: repoRoot).run();
  for (final f in findings) {
    final mark = switch (f.level) {
      DoctorLevel.ok => '[ok]',
      DoctorLevel.warning => '[!!]',
      DoctorLevel.error => '[xx]',
    };
    stdout.writeln('$mark ${f.message}');
    if (f.fix != null) stdout.writeln('     fix: ${f.fix}');
  }
  if (Doctor.hasErrors(findings)) {
    stderr.writeln('\nDoctor found problems that will break the build.');
    exit(1);
  }
  stdout.writeln('\nDoctor: nothing blocking.');
}

void _handleAdd(FeatureScaffolder scaffolder, List<String> args) {
  final opts = AddOptions.parse(args);
  final result = scaffolder.add(
    opts.name,
    seed: opts.seed,
    dryRun: opts.dryRun,
    noMenu: opts.noMenu,
    title: opts.title,
    subtitle: opts.subtitle,
    description: opts.description,
    icon: opts.icon,
    color: opts.color,
    access: opts.access,
    order: opts.order,
    apiHost: opts.apiHost,
    apiUrls: opts.apiUrls.isNotEmpty ? opts.apiUrls : null,
    apiAuth: opts.apiAuth,
    apiTokenDefine: opts.apiTokenDefine,
    apiHeader: opts.apiHeader,
    apiPrefix: opts.apiPrefix,
  );
  if (!result.success) {
    stderr.writeln('Error: ${result.message}');
    exit(1);
  }
  stdout.writeln(result.message);
}

void _handleRemove(FeatureScaffolder scaffolder, List<String> args) {
  final opts = RemoveOptions.parse(args);
  final result = scaffolder.remove(
    opts.name,
    force: opts.force,
    dryRun: opts.dryRun,
  );
  if (!result.success) {
    stderr.writeln('Error: ${result.message}');
    exit(1);
  }
  stdout.writeln(result.message);
}

String _findRepoRoot() {
  var dir = Directory.current;
  while (true) {
    if (File(p.join(dir.path, 'melos.yaml')).existsSync()) {
      return dir.path;
    }
    final parent = dir.parent;
    if (parent.path == dir.path) {
      break;
    }
    dir = parent;
  }
  return Directory.current.path;
}
