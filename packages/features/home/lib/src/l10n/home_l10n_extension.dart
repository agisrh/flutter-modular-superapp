import 'package:flutter/widgets.dart';
import 'package:home/l10n/home_localizations.dart';

/// Extension to make usage of [HomeLocalizations] easier.
/// Instead of `HomeLocalizations.of(context)!`, you can use `context.l10n`.
extension HomeLocalizationsX on BuildContext {
  HomeLocalizations get l10n => HomeLocalizations.of(this)!;
}

