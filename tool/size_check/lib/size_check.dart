import 'dart:io';

/// Default maximum number of lines for one file.
const defaultLimit = 300;

const _extensions = {'.dart', '.tmpl', '.md'};

const _skippedDirs = {
  '.git',
  '.dart_tool',
  '.fvm',
  '.idea',
  '.vscode',
  'build',
  'node_modules',
  'ios',
  'android',
  'macos',
  'linux',
  'windows',
  'web',
  'Pods',
};

/// Markdown that is working material rather than maintained documentation.
const _skippedPrefixes = ['docs/tasks/', 'docs/audit/'];

final _generated = RegExp(
  r'(\.g\.dart|\.freezed\.dart|\.config\.dart|_localizations(_\w+)?\.dart|firebase_options_\w+\.dart)$',
);

/// A temporary exception: [path] may keep up to [maxLines] lines until it is split.
class AllowlistEntry {
  const AllowlistEntry(this.path, this.maxLines);

  final String path;
  final int maxLines;
}

class SizeReport {
  const SizeReport({
    required this.tooLong,
    required this.grown,
    required this.stale,
  });

  /// Files over the limit that have no allowlist entry.
  final Map<String, int> tooLong;

  /// Allowlisted files that grew past their recorded size.
  final Map<String, int> grown;

  /// Allowlist entries whose file is gone or is now within the limit.
  final List<String> stale;

  bool get ok => tooLong.isEmpty && grown.isEmpty && stale.isEmpty;
}

/// Parses lines such as `path/to/file.dart 412  # reason`; blank lines and `#` comments are ignored.
List<AllowlistEntry> parseAllowlist(String text) {
  final entries = <AllowlistEntry>[];
  for (final raw in text.split('\n')) {
    final line = raw.split('#').first.trim();
    if (line.isEmpty) continue;
    final parts = line.split(RegExp(r'\s+'));
    if (parts.length != 2 || int.tryParse(parts[1]) == null) {
      throw FormatException(
          'Invalid allowlist line: "$raw" (expected "<path> <maxLines>")');
    }
    entries.add(AllowlistEntry(parts[0], int.parse(parts[1])));
  }
  return entries;
}

/// Returns the line count of every checked file under [root], keyed by repo-relative path.
Map<String, int> measure(String root) {
  final sizes = <String, int>{};
  final base = Directory(root).absolute.path;
  for (final entity
      in Directory(root).listSync(recursive: true, followLinks: false)) {
    if (entity is! File) continue;
    final relative =
        entity.absolute.path.substring(base.length + 1).replaceAll('\\', '/');
    if (!_isChecked(relative)) continue;
    sizes[relative] = entity.readAsLinesSync().length;
  }
  return sizes;
}

bool _isChecked(String relative) {
  final segments = relative.split('/');
  if (segments.take(segments.length - 1).any(_skippedDirs.contains))
    return false;
  if (!_extensions.any(relative.endsWith)) return false;
  if (_generated.hasMatch(relative)) return false;
  return !_skippedPrefixes.any(relative.startsWith);
}

SizeReport evaluate(
  Map<String, int> sizes,
  List<AllowlistEntry> allowlist, {
  int limit = defaultLimit,
}) {
  final allowed = {for (final e in allowlist) e.path: e.maxLines};
  final tooLong = <String, int>{};
  final grown = <String, int>{};
  for (final entry in sizes.entries) {
    if (entry.value <= limit) continue;
    final max = allowed[entry.key];
    if (max == null) {
      tooLong[entry.key] = entry.value;
    } else if (entry.value > max) {
      grown[entry.key] = entry.value;
    }
  }
  final stale = [
    for (final e in allowlist)
      if ((sizes[e.path] ?? 0) <= limit) e.path,
  ];
  return SizeReport(tooLong: tooLong, grown: grown, stale: stale);
}
