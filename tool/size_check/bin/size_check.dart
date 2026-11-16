import 'dart:io';

import '../lib/size_check.dart';

/// Usage: dart run tool/size_check/bin/size_check.dart [--limit=300] [--print-allowlist]
void main(List<String> args) {
  var limit = defaultLimit;
  var printAllowlist = false;
  for (final arg in args) {
    if (arg.startsWith('--limit=')) {
      limit = int.parse(arg.substring('--limit='.length));
    } else if (arg == '--print-allowlist') {
      printAllowlist = true;
    } else {
      stderr.writeln('Unknown option "$arg".');
      exit(64);
    }
  }

  final root = _findRepoRoot();
  final sizes = measure(root);

  if (printAllowlist) {
    final over = sizes.entries.where((e) => e.value > limit).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    for (final e in over) {
      stdout.writeln('${e.key} ${e.value}');
    }
    return;
  }

  final allowlistFile = File('$root/tool/size_check/allowlist.txt');
  final allowlist = allowlistFile.existsSync()
      ? parseAllowlist(allowlistFile.readAsStringSync())
      : <AllowlistEntry>[];
  final report = evaluate(sizes, allowlist, limit: limit);

  if (report.ok) {
    stdout.writeln(
      'size_check: every file is within $limit lines (${allowlist.length} temporary exceptions).',
    );
    return;
  }
  for (final e in report.tooLong.entries) {
    stderr.writeln('TOO LONG  ${e.key}: ${e.value} lines (limit $limit). Split it.');
  }
  for (final e in report.grown.entries) {
    stderr.writeln(
      'GREW      ${e.key}: ${e.value} lines, above its recorded exception. Split it instead of growing it.',
    );
  }
  for (final path in report.stale) {
    stderr.writeln(
      'STALE     $path is within the limit (or gone): remove it from tool/size_check/allowlist.txt.',
    );
  }
  exit(1);
}

String _findRepoRoot() {
  var dir = Directory.current.absolute;
  while (!File('${dir.path}/melos.yaml').existsSync()) {
    final parent = dir.parent;
    if (parent.path == dir.path) return Directory.current.path;
    dir = parent;
  }
  return dir.path;
}
