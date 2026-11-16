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
    print('''

Firebase adds push notifications and crash reports. How do you want to set it up?
  now    connect your Firebase projects (needs the Firebase CLI and a login)
  later  keep Firebase, configure it after setup; the app builds meanwhile (recommended)
  none   do not use Firebase; it is removed from the project''');
    while (true) {
      final answer = prompter
          .ask('Firebase (now/later/none)', defaultValue: 'later')
          .toLowerCase();
      final mode =
          FirebaseMode.values.where((m) => m.name == answer).firstOrNull;
      if (mode != null) return mode;
      print('Please answer now, later or none.');
    }
  }
}
