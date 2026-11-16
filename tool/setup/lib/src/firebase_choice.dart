import 'answers.dart';
import 'prompter.dart';

/// What the owner decided about Firebase.
class FirebaseChoice {
  const FirebaseChoice(this.mode, this.projects);

  final FirebaseMode mode;

  /// Firebase project id per flavor; only meaningful for [FirebaseMode.now].
  final Map<String, String> projects;

  /// Uses the flags that were given and asks for the rest; with [interactive] false nothing is asked and the mode
  /// defaults to `later`, which never needs an account.
  static FirebaseChoice resolve(
    Prompter prompter, {
    required bool interactive,
    FirebaseMode? mode,
    Map<String, String> projects = const {},
  }) {
    final chosen =
        mode ?? (interactive ? _askMode(prompter) : FirebaseMode.later);
    if (chosen != FirebaseMode.now) return FirebaseChoice(chosen, const {});

    final ids = {...projects};
    if (interactive) {
      prompter.note(
          'Enter the project ID as shown in the Firebase console under Project settings (not the display name). '
          'Leave a flavor empty to configure it later.');
      for (final flavor in flavors) {
        if (ids.containsKey(flavor)) continue;
        final answer = prompter.ask(
            'Firebase project id for $flavor (empty = configure later)',
            defaultValue: '');
        if (answer.isNotEmpty) ids[flavor] = answer;
      }
    }
    return FirebaseChoice(chosen, ids);
  }

  static FirebaseMode _askMode(Prompter prompter) {
    prompter.heading('Firebase');
    prompter.note(
        'Firebase adds push notifications and crash reports. If you choose "now", create the Firebase project(s) in the '
        'Firebase console first (https://console.firebase.google.com), one per flavor or one for all, and install the '
        'Firebase CLI. Not ready yet? Choose "later".',
        important: true);
    final value = prompter.choose(
        'How do you want to set up Firebase?',
        const [
          PromptChoice('later', 'later',
              'keep Firebase, configure it after setup; the app builds meanwhile (recommended)'),
          PromptChoice('now', 'now',
              'connect your Firebase projects with flutterfire during setup'),
          PromptChoice('none', 'none',
              'no Firebase: it is removed and the wizard cannot add it back'),
        ],
        defaultValue: 'later');
    return FirebaseMode.values.firstWhere((m) => m.name == value);
  }
}
