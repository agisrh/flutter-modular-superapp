import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'home_localizations_en.dart';
import 'home_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of HomeLocalizations
/// returned by `HomeLocalizations.of(context)`.
///
/// Applications need to include `HomeLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/home_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: HomeLocalizations.localizationsDelegates,
///   supportedLocales: HomeLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the HomeLocalizations.supportedLocales
/// property.
abstract class HomeLocalizations {
  HomeLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static HomeLocalizations? of(BuildContext context) {
    return Localizations.of<HomeLocalizations>(context, HomeLocalizations);
  }

  static const LocalizationsDelegate<HomeLocalizations> delegate =
      _HomeLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id')
  ];

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeTitle;

  /// No description provided for @homeTabActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get homeTabActivity;

  /// No description provided for @homeTabAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get homeTabAccount;

  /// No description provided for @homeNotificationsLabel.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get homeNotificationsLabel;

  /// No description provided for @homeOpenNotificationsMessage.
  ///
  /// In en, this message translates to:
  /// **'Opening Notifications'**
  String get homeOpenNotificationsMessage;

  /// No description provided for @homeDeviceReadyMessage.
  ///
  /// In en, this message translates to:
  /// **'Device is ready to use'**
  String get homeDeviceReadyMessage;

  /// Snackbar message shown when tapping an operational module
  ///
  /// In en, this message translates to:
  /// **'Opening {appName}'**
  String homeOpeningAppMessage(String appName);

  /// No description provided for @homeDeviceStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Device Status'**
  String get homeDeviceStatusTitle;

  /// No description provided for @homeStorageLeftLabel.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get homeStorageLeftLabel;

  /// No description provided for @homeNetworkLabel.
  ///
  /// In en, this message translates to:
  /// **'Network'**
  String get homeNetworkLabel;

  /// No description provided for @homeNetworkOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get homeNetworkOnline;

  /// No description provided for @homeNetworkOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get homeNetworkOffline;

  /// No description provided for @homeGpsLabel.
  ///
  /// In en, this message translates to:
  /// **'GPS'**
  String get homeGpsLabel;

  /// No description provided for @homeGpsActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get homeGpsActive;

  /// No description provided for @homeGpsOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get homeGpsOff;

  /// No description provided for @homeCameraLabel.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get homeCameraLabel;

  /// No description provided for @homeCameraReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get homeCameraReady;

  /// No description provided for @homeCameraPermission.
  ///
  /// In en, this message translates to:
  /// **'Permission'**
  String get homeCameraPermission;

  /// No description provided for @homeAppMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'App Menu'**
  String get homeAppMenuTitle;

  /// No description provided for @homeAppMenuSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Select an available operational module'**
  String get homeAppMenuSubtitle;

  /// No description provided for @homeAppMenuEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No modules available'**
  String get homeAppMenuEmptyTitle;

  /// No description provided for @homeAppMenuEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Operational modules will appear once installed and permitted for your account.'**
  String get homeAppMenuEmptySubtitle;

  /// No description provided for @homeMenuLoadFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Failed to load modules'**
  String get homeMenuLoadFailedTitle;

  /// No description provided for @homeRetryButton.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get homeRetryButton;

  /// No description provided for @homeFeatureComingSoonDescription.
  ///
  /// In en, this message translates to:
  /// **'This feature is under development and will be available soon.'**
  String get homeFeatureComingSoonDescription;

  /// No description provided for @homePermissionsUnavailableBanner.
  ///
  /// In en, this message translates to:
  /// **'Unable to verify additional module permissions. Showing public modules only.'**
  String get homePermissionsUnavailableBanner;

  /// No description provided for @homeViewGridLabel.
  ///
  /// In en, this message translates to:
  /// **'Grid view'**
  String get homeViewGridLabel;

  /// No description provided for @homeViewListLabel.
  ///
  /// In en, this message translates to:
  /// **'List view'**
  String get homeViewListLabel;
}

class _HomeLocalizationsDelegate
    extends LocalizationsDelegate<HomeLocalizations> {
  const _HomeLocalizationsDelegate();

  @override
  Future<HomeLocalizations> load(Locale locale) {
    return SynchronousFuture<HomeLocalizations>(
        lookupHomeLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_HomeLocalizationsDelegate old) => false;
}

HomeLocalizations lookupHomeLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return HomeLocalizationsEn();
    case 'id':
      return HomeLocalizationsId();
  }

  throw FlutterError(
      'HomeLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
