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
  String get homeTabActivity => 'Aktivitas';

  @override
  String get homeTabAccount => 'Akun';

  @override
  String get homeNotificationsLabel => 'Notifikasi';

  @override
  String get homeOpenNotificationsMessage => 'Membuka Notifikasi';

  @override
  String get homeDeviceReadyMessage => 'Perangkat siap digunakan';

  @override
  String homeOpeningAppMessage(String appName) {
    return 'Membuka $appName';
  }

  @override
  String get homeDeviceStatusTitle => 'Status Perangkat';

  @override
  String get homeStorageLeftLabel => 'Tersisa';

  @override
  String get homeNetworkLabel => 'Jaringan';

  @override
  String get homeNetworkOnline => 'Online';

  @override
  String get homeNetworkOffline => 'Offline';

  @override
  String get homeGpsLabel => 'GPS';

  @override
  String get homeGpsActive => 'Aktif';

  @override
  String get homeGpsOff => 'Mati';

  @override
  String get homeCameraLabel => 'Kamera';

  @override
  String get homeCameraReady => 'Siap';

  @override
  String get homeCameraPermission => 'Izin';

  @override
  String get homeAppMenuTitle => 'Menu Aplikasi';

  @override
  String get homeAppMenuSubtitle => 'Pilih modul operasional yang tersedia';

  @override
  String get homeAppMenuEmptyTitle => 'Belum ada modul tersedia';

  @override
  String get homeAppMenuEmptySubtitle =>
      'Modul operasional akan muncul jika terpasang dan diizinkan untuk akun Anda.';

  @override
  String get homeMenuLoadFailedTitle => 'Gagal memuat modul';

  @override
  String get homeRetryButton => 'Coba Lagi';

  @override
  String get homeFeatureComingSoonDescription =>
      'Fitur ini sedang dalam pengembangan dan akan segera tersedia.';

  @override
  String get homePermissionsUnavailableBanner =>
      'Gagal memverifikasi izin modul tambahan. Hanya menampilkan modul publik.';

  @override
  String get homeViewGridLabel => 'Tampilan grid';

  @override
  String get homeViewListLabel => 'Tampilan list';
}
