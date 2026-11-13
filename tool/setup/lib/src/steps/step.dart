import '../answers.dart';
import '../repo.dart';

/// Collects what a step did and what the owner still has to do by hand.
class SetupReport {
  final changes = <String>[];
  final warnings = <String>[];
  final nextSteps = <String>[];
}

abstract class SetupStep {
  String get name;

  void apply(Repo repo, SetupAnswers answers, SetupReport report);
}
