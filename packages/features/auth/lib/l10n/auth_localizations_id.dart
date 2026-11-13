// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'auth_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AuthLocalizationsId extends AuthLocalizations {
  AuthLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get loginTitle => 'Selamat Datang';

  @override
  String get loginUsernameLabel => 'Username';

  @override
  String get loginPasswordLabel => 'Kata Sandi';

  @override
  String get loginPasswordHint => 'Masukkan kata sandi Anda';

  @override
  String get loginButton => 'Masuk';

  @override
  String get loginUsernameHint => 'Masukkan username Anda';

  @override
  String get loginEmailLabel => 'Email';

  @override
  String get loginEmailHint => 'Masukkan email Anda';

  @override
  String get loginSubtitle =>
      'Masuk untuk melanjutkan.';

  @override
  String get loginForgotPassword => 'Lupa Kata Sandi?';

  @override
  String get forgotPasswordTitle => 'Lupa Kata Sandi';

  @override
  String get loginErrorNoToken =>
      'Login gagal: sesi tidak diterima dari server. Silakan coba lagi.';

  @override
  String placeholderDescription(String title) {
    return 'Halaman $title sedang dalam pengembangan.';
  }
}
