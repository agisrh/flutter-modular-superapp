import 'answers.dart';
import 'prompter.dart';

/// Short explanations shown before a question, so nobody has to guess what an answer means.
abstract final class Hints {
  static const appName =
      'The name shown under the app icon and in the stores, for example "Super App".';
  static const package =
      'The internal Dart package name: lowercase letters, digits and underscores. Enter accepts the suggestion.';
  static const org =
      'Your company\'s reverse domain, for example id.company. The app id becomes <org>.<package without underscores>.\n'
      'If the app already exists in a store, you can enter its exact ids in the next question.';
  static const baseUrls =
      'The address of your backend, without a path, for example https://api.company.com.\n'
      'No backend yet? Keep the examples: demo mode answers without a server. Production must use https.';
  static const holder =
      'Written into the license file, for example your company name.';
}

/// Wraps a validator that throws [AnswerException] as an [AnswerCheck].
AnswerCheck checking(String Function(String) validate) => (answer) {
      try {
        validate(answer);
        return null;
      } on AnswerException catch (e) {
        return e.message;
      }
    };

/// The questions the wizard asks that need more than a plain answer.
abstract final class Questions {
  static String slug(String name) {
    final slug = name
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    return RegExp(r'^[a-z]').hasMatch(slug) ? slug : 'app_$slug';
  }

  static const defaultBaseUrls = {
    'development': 'https://api-dev.example.test',
    'staging': 'https://api-stg.example.test',
    'production': 'https://api.example.test',
  };

  /// The base URL of every flavor: the given ones, asked ones or the examples.
  static Map<String, String> baseUrls(
      Prompter prompter, Map<String, String> given,
      {required bool interactive}) {
    if (interactive && given.length < flavors.length) {
      prompter.heading('Backend');
      prompter.note(Hints.baseUrls);
    }
    return {
      for (final f in flavors)
        f: SetupAnswers.validateUrl(
          f,
          given[f] ??
              (interactive
                  ? prompter.ask('Base URL for $f',
                      defaultValue: defaultBaseUrls[f],
                      check: checking((v) => SetupAnswers.validateUrl(f, v)))
                  : defaultBaseUrls[f]!),
        ),
    };
  }

  static bool demoMode(Prompter prompter) {
    prompter.note(
        'Demo mode answers API calls with built-in sample data, so the app runs without a backend. It only applies to the development flavor.');
    return prompter.yesNo('Use demo mode in the development flavor?',
        defaultYes: true);
  }

  static LoginIdentifierKind login(Prompter prompter) {
    prompter.note(
        'What your users type to sign in. It also sets the field name sent to your login endpoint.');
    final value = prompter.choose(
        'Users sign in with',
        const [
          PromptChoice('email', 'email', 'an email address'),
          PromptChoice(
              'username', 'username', 'a username or an employee number'),
        ],
        defaultValue: 'email');
    return LoginIdentifierKind.values.firstWhere((k) => k.name == value);
  }

  static UiKit kit(Prompter prompter) {
    final value = prompter.choose(
        'UI kit',
        const [
          PromptChoice(
              'tecta', 'tecta', 'the design system this template is built on'),
          PromptChoice('material', 'material',
              'plain Material widgets, no extra dependency'),
        ],
        defaultValue: 'tecta');
    return UiKit.values.firstWhere((k) => k.name == value);
  }

  /// The ids of apps that already exist in Google Play and the App Store, or null for a new app.
  static ({String android, String ios})? storeIds(
      Prompter prompter, String suggested) {
    if (!prompter.yesNo(
        'Does the app already exist in Google Play or the App Store?',
        defaultYes: false)) {
      return null;
    }
    prompter.note(
        'Use the ids exactly as they are in the stores; they cannot be changed after release.',
        important: true);
    final android = prompter.ask('Android application id',
        defaultValue: suggested,
        check: checking(SetupAnswers.validateAndroidId));
    final ios = prompter.ask('iOS bundle id',
        defaultValue: android, check: checking(SetupAnswers.validateIosId));
    return (android: android, ios: ios);
  }

  static LicenseKind license(Prompter prompter) {
    prompter.note(
        'The template ships an MIT license in its author\'s name. Company code usually needs its own.');
    final value = prompter.choose(
        'License of your project',
        const [
          PromptChoice('proprietary', 'proprietary',
              'private company code, all rights reserved (recommended for company apps)'),
          PromptChoice('mit', 'mit', 'open source under the MIT license'),
          PromptChoice('none', 'none', 'no license file'),
          PromptChoice('keep', 'keep', 'keep the template\'s license as it is'),
        ],
        defaultValue: 'proprietary');
    return LicenseKind.values.firstWhere((k) => k.name == value);
  }
}
