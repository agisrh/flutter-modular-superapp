/// The three flavors every project built from the template has.
const flavors = ['development', 'staging', 'production'];

/// Suffix of the application id and of the display name per flavor.
const flavorIdSuffix = {
  'development': '.dev',
  'staging': '.stg',
  'production': ''
};
const flavorNameSuffix = {
  'development': ' Dev',
  'staging': ' Stg',
  'production': ''
};

enum UiKit { tecta, material }

enum EnvelopePreset { standard, raw }

class AnswerException implements Exception {
  const AnswerException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// What users type to sign in.
enum LoginIdentifierKind { username, email }

/// The license file of the new project.
///
/// `proprietary` is for private company code, `mit` for open source, `none` removes the file and `keep` leaves the
/// template's own MIT license (which names the template's author) untouched.
enum LicenseKind { proprietary, mit, none, keep }

/// How Firebase is wired in.
///
/// `now` registers the apps in your Firebase projects with flutterfire, `later` keeps the package with placeholder
/// files so the app builds and Firebase can be configured afterwards, `none` removes Firebase completely.
enum FirebaseMode { none, later, now }

/// Everything the wizard needs to customize a clone.
class SetupAnswers {
  const SetupAnswers({
    required this.appName,
    required this.packageName,
    required this.orgId,
    required this.uiKit,
    required this.envelope,
    required this.loginIdentifier,
    required this.firebase,
    required this.demoMode,
    required this.baseUrls,
    this.firebaseProjects = const {},
    this.runFlutterfire = false,
    this.androidId,
    this.iosId,
    this.license = LicenseKind.keep,
    this.licenseHolder = '',
  });

  final String appName;
  final String packageName;
  final String orgId;
  final UiKit uiKit;
  final EnvelopePreset envelope;
  final LoginIdentifierKind loginIdentifier;
  final FirebaseMode firebase;
  final bool demoMode;

  /// Base URL per flavor (see [flavors]).
  final Map<String, String> baseUrls;

  /// Firebase project id per flavor, only used with [FirebaseMode.now].
  final Map<String, String> firebaseProjects;

  /// Whether the wizard may run flutterfire itself (it still asks before each flavor unless set non-interactively).
  final bool runFlutterfire;

  /// The Android application id and the iOS bundle id when the apps already exist in the stores; both default to
  /// [applicationId].
  final String? androidId;
  final String? iosId;

  final LicenseKind license;

  /// Who holds the copyright, written into the license file.
  final String licenseHolder;

  /// Application id and iOS bundle id of the production flavor; underscores are not allowed in bundle ids.
  String get applicationId => '$orgId.${packageName.replaceAll('_', '')}';

  /// Base ids of the production flavor, per platform.
  String get androidBaseId => androidId ?? applicationId;
  String get iosBaseId => iosId ?? applicationId;

  String androidIdFor(String flavor) =>
      '$androidBaseId${flavorIdSuffix[flavor]}';

  String iosIdFor(String flavor) => '$iosBaseId${flavorIdSuffix[flavor]}';

  /// Class name of the root widget, for example `MyShopApp`.
  String get className {
    final pascal = packageName
        .split('_')
        .map((w) => w[0].toUpperCase() + w.substring(1))
        .join();
    return pascal.endsWith('App') ? pascal : '${pascal}App';
  }

  static final _package = RegExp(r'^[a-z][a-z0-9_]*$');
  static final _org = RegExp(r'^[a-z][a-z0-9]*(\.[a-z][a-z0-9]*)+$');
  static final _androidId =
      RegExp(r'^[a-zA-Z][a-zA-Z0-9_]*(\.[a-zA-Z][a-zA-Z0-9_]*)+$');
  static final _iosId = RegExp(r'^[a-zA-Z0-9-]+(\.[a-zA-Z0-9-]+)+$');

  static String validateAppName(String value) {
    final v = value.trim();
    if (v.isEmpty)
      throw const AnswerException('The app name must not be empty.');
    if (v.contains('"') || v.contains(r'\') || v.contains('\n')) {
      throw const AnswerException(
          'The app name must not contain quotes, backslashes or line breaks.');
    }
    return v;
  }

  static String validatePackage(String value) {
    final v = value.trim();
    if (!_package.hasMatch(v)) {
      throw AnswerException(
          'Package name "$v" must be lower snake_case (letters, digits, underscore; start with a letter).');
    }
    return v;
  }

  static String validateOrg(String value) {
    final v = value.trim();
    if (!_org.hasMatch(v)) {
      throw AnswerException(
          'Organization id "$v" must be a reverse domain such as com.acme (lowercase, at least two parts).');
    }
    return v;
  }

  /// The Android application id: dot separated segments of letters, digits and underscores.
  static String validateAndroidId(String value) {
    final v = value.trim();
    if (!_androidId.hasMatch(v)) {
      throw AnswerException(
          'Android application id "$v" must look like id.company.app: segments of letters, digits and underscores separated by dots.');
    }
    return v;
  }

  /// The iOS bundle id: dot separated segments of letters, digits and hyphens.
  static String validateIosId(String value) {
    final v = value.trim();
    if (!_iosId.hasMatch(v)) {
      throw AnswerException(
          'iOS bundle id "$v" must look like id.company.app: segments of letters, digits and hyphens separated by dots.');
    }
    return v;
  }

  /// A base URL must be absolute http(s); production must use https.
  static String validateUrl(String flavor, String value) {
    final v = value.trim();
    final uri = Uri.tryParse(v);
    if (uri == null ||
        !uri.hasScheme ||
        uri.host.isEmpty ||
        !(uri.scheme == 'http' || uri.scheme == 'https')) {
      throw AnswerException(
          'Base URL for $flavor "$v" must be an absolute http(s) URL.');
    }
    if (flavor == 'production' && uri.scheme != 'https') {
      throw AnswerException('Base URL for production "$v" must use https.');
    }
    return v;
  }
}
