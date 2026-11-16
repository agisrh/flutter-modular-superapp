import 'dart:io';
import 'package:path/path.dart' as p;

import 'doctor.dart';

/// Distinctive Indonesian words that are not English words. A line that contains one of them
/// in code, comments, messages or documentation is reported: everything in the repository is
/// English, except the Indonesian l10n translation files.
const _indonesianWords = [
  'yang',
  'dan',
  'atau',
  'dengan',
  'untuk',
  'tidak',
  'belum',
  'sudah',
  'silakan',
  'gagal',
  'berhasil',
  'wajib',
  'diisi',
  'harus',
  'boleh',
  'jangan',
  'karena',
  'masukkan',
  'pilih',
  'periksa',
  'mohon',
  'simpan',
  'hapus',
  'batal',
  'tambah',
  'kontainer',
  'kosong',
  'halaman',
  'tombol',
  'pesan',
  'pengguna',
  'aplikasi',
  'layanan',
  'teks',
  'garis',
  'warna',
  'ikon',
  'judul',
  'subjudul',
  'deskripsi',
  'akses',
  'urutan',
  'coba',
  'koneksi',
  'terputus',
  'sesi',
  'sandi',
  'profil',
  'beranda',
  'tampilan',
  'lapangan',
  'pencatatan',
  'pelacakan',
  'pergerakan',
  'operasional',
  'petugas',
  'dari',
  'pada',
  'akan',
  'juga',
  'bisa',
  'dapat',
  'bila',
  'jika',
  'sebaiknya',
  'penting',
  'tinggal',
  'lari',
];

final _wordPattern = RegExp(
  r'\b(' + _indonesianWords.join('|') + r')\b',
  caseSensitive: false,
);

const _extensions = {
  '.dart',
  '.tmpl',
  '.md',
  '.yaml',
  '.yml',
  '.json',
  '.arb',
  '.sh',
  '.kts'
};

const _skippedDirs = {
  '.git',
  '.dart_tool',
  '.fvm',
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

final _skippedFiles = RegExp(
  r'(_id\.arb(\.tmpl)?$|_localizations_id\.dart$|\.g\.dart$|\.config\.dart$|pubspec\.lock$|doctor_language(_test)?\.dart$)',
);

const _skippedPrefixes = ['docs/tasks/', 'docs/audit/'];

/// Reports Indonesian text outside the l10n translation files.
List<DoctorFinding> checkLanguage(
    {required String repoRoot, int maxLines = 10}) {
  final hits = <String>[];
  for (final entity
      in Directory(repoRoot).listSync(recursive: true, followLinks: false)) {
    if (entity is! File) continue;
    final relative =
        p.relative(entity.path, from: repoRoot).replaceAll('\\', '/');
    final segments = relative.split('/');
    if (segments.take(segments.length - 1).any(_skippedDirs.contains)) continue;
    if (!_extensions.contains(p.extension(relative)) ||
        _skippedFiles.hasMatch(relative)) continue;
    if (_skippedPrefixes.any(relative.startsWith)) continue;
    final lines = entity.readAsLinesSync();
    for (var i = 0; i < lines.length; i++) {
      final match = _wordPattern.firstMatch(lines[i]);
      if (match != null) hits.add('$relative:${i + 1} ("${match.group(1)}")');
    }
  }
  if (hits.isEmpty) {
    return const [
      DoctorFinding(
          DoctorLevel.ok, 'Everything outside l10n translations is English')
    ];
  }
  final shown = hits.take(maxLines).join(', ');
  final more =
      hits.length > maxLines ? ' and ${hits.length - maxLines} more' : '';
  return [
    DoctorFinding(
      DoctorLevel.error,
      'Indonesian text found outside the l10n translation files: $shown$more.',
      fix:
          'translate it to English (only *_id.arb and its generated Dart may stay Indonesian)',
    ),
  ];
}
