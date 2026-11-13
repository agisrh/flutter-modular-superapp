// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'home_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class HomeLocalizationsId extends HomeLocalizations {
  HomeLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get homeTitle => 'Beranda';

  @override
  String get homeAppMenuEmptyTitle => 'Belum ada fitur tersedia';

  @override
  String get homeAppMenuEmptySubtitle =>
      'Fitur akan muncul jika terpasang dan diizinkan untuk akun Anda.';

  @override
  String get homeMenuLoadFailedTitle => 'Gagal memuat modul';

  @override
  String get homeRetryButton => 'Coba Lagi';

  @override
  String get homePermissionsUnavailableBanner =>
      'Gagal memverifikasi izin modul tambahan. Hanya menampilkan modul publik.';
}
