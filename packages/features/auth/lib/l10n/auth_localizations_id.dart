// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'auth_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AuthLocalizationsId extends AuthLocalizations {
  AuthLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get loginTitle => 'Selamat datang kembali';

  @override
  String get loginUsernameLabel => 'Nama Pengguna';

  @override
  String get loginPasswordLabel => 'Kata Sandi';

  @override
  String get loginPasswordHint => 'Masukkan kata sandi Anda';

  @override
  String get loginButton => 'Masuk';

  @override
  String get loginEmailHint => 'Masukkan nama pengguna Anda';

  @override
  String get loginSubtitle => 'Masuk untuk melanjutkan ke SuperApp';
}
