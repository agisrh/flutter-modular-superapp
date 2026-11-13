import 'dart:io';

import 'package:path/path.dart' as p;

/// Copies the real repository (sources only) into a temp dir so steps run against true files.
Directory copyRepo() {
  final root =
      Directory(p.normalize(p.join(Directory.current.path, '..', '..')));
  final target = Directory.systemTemp.createTempSync('setup_test_');
  const skip = {
    '.git',
    '.dart_tool',
    'build',
    '.fvm',
    'Pods',
    '.gradle',
    'node_modules'
  };
  for (final entity in root.listSync(recursive: true, followLinks: false)) {
    final rel = p.relative(entity.path, from: root.path);
    if (p.split(rel).any(skip.contains)) continue;
    if (entity is File) {
      File(p.join(target.path, rel))
        ..createSync(recursive: true)
        ..writeAsBytesSync(entity.readAsBytesSync());
    }
  }
  return target;
}
