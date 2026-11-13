// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'home_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class HomeLocalizationsEn extends HomeLocalizations {
  HomeLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get homeTitle => 'Home';

  @override
  String get homeAppMenuEmptyTitle => 'No features available';

  @override
  String get homeAppMenuEmptySubtitle =>
      'Features will appear once they are installed and permitted for your account.';

  @override
  String get homeMenuLoadFailedTitle => 'Failed to load modules';

  @override
  String get homeRetryButton => 'Try Again';

  @override
  String get homePermissionsUnavailableBanner =>
      'Unable to verify additional module permissions. Showing public modules only.';
}
