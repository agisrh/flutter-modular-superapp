import 'package:flutter/widgets.dart';
import 'package:core_ui/l10n/core_localizations.dart';

/// Extension to make usage of [CoreLocalizations] easier.
/// Instead of `CoreLocalizations.of(context)!`, you can use `context.coreL10n`.
extension CoreLocalizationsX on BuildContext {
  CoreLocalizations get coreL10n => CoreLocalizations.of(this)!;
}
