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
  String get homeTabActivity => 'Activity';

  @override
  String get homeTabAccount => 'Account';

  @override
  String get homeNotificationsLabel => 'Notifications';

  @override
  String get homeOpenNotificationsMessage => 'Opening Notifications';

  @override
  String get homeDeviceReadyMessage => 'Device is ready to use';

  @override
  String homeOpeningAppMessage(String appName) {
    return 'Opening $appName';
  }

  @override
  String get homeDeviceStatusTitle => 'Device Status';

  @override
  String get homeStorageLeftLabel => 'Left';

  @override
  String get homeNetworkLabel => 'Network';

  @override
  String get homeNetworkOnline => 'Online';

  @override
  String get homeNetworkOffline => 'Offline';

  @override
  String get homeGpsLabel => 'GPS';

  @override
  String get homeGpsActive => 'Active';

  @override
  String get homeGpsOff => 'Off';

  @override
  String get homeCameraLabel => 'Camera';

  @override
  String get homeCameraReady => 'Ready';

  @override
  String get homeCameraPermission => 'Permission';

  @override
  String get homeAppMenuTitle => 'App Menu';

  @override
  String get homeAppMenuSubtitle => 'Select an available operational module';

  @override
  String get homeAppMenuEmptyTitle => 'No modules available';

  @override
  String get homeAppMenuEmptySubtitle =>
      'Operational modules will appear once installed and permitted for your account.';

  @override
  String get homeMenuLoadFailedTitle => 'Failed to load modules';

  @override
  String get homeRetryButton => 'Try Again';

  @override
  String get homeFeatureComingSoonDescription =>
      'This feature is under development and will be available soon.';

  @override
  String get homePermissionsUnavailableBanner =>
      'Unable to verify additional module permissions. Showing public modules only.';

  @override
  String get homeViewGridLabel => 'Grid view';

  @override
  String get homeViewListLabel => 'List view';
}
