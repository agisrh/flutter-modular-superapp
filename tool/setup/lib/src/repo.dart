import 'dart:io';

import 'package:path/path.dart' as p;

/// File access relative to the repository root, so steps stay small and testable.
class Repo {
  Repo(this.root);

  final String root;

  String path(String relative) => p.join(root, relative);

  bool exists(String relative) =>
      File(path(relative)).existsSync() ||
      Directory(path(relative)).existsSync();

  String read(String relative) => File(path(relative)).readAsStringSync();

  void write(String relative, String content) {
    final file = File(path(relative));
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(content);
  }

  void delete(String relative) {
    final file = File(path(relative));
    if (file.existsSync()) file.deleteSync();
    final dir = Directory(path(relative));
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  }

  /// Replaces each pair in order in [relative]; returns false when nothing changed.
  bool replace(String relative, List<(String, String)> pairs) {
    if (!File(path(relative)).existsSync()) return false;
    final original = read(relative);
    var text = original;
    for (final (from, to) in pairs) {
      text = text.replaceAll(from, to);
    }
    if (text == original) return false;
    write(relative, text);
    return true;
  }

  /// Files under [directory] with one of [extensions], relative to the root.
  List<String> files(String directory, Set<String> extensions) {
    final dir = Directory(path(directory));
    if (!dir.existsSync()) return const [];
    return [
      for (final entity in dir.listSync(recursive: true, followLinks: false))
        if (entity is File && extensions.contains(p.extension(entity.path)))
          p.relative(entity.path, from: root).replaceAll('\\', '/'),
    ];
  }
}
