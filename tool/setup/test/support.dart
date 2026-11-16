import 'dart:async';
import 'dart:io';

import 'package:setup/setup.dart';

import 'package:path/path.dart' as p;

/// Copies the real repository (sources only) into a temp dir so steps run against true files.
Directory copyRepo() {
  final root =
      Directory(p.normalize(p.join(Directory.current.path, '..', '..')));
  final target = Directory.systemTemp.createTempSync('setup_test_');
  const skip = {
    '.git',
    '.dart_tool',
    'build',
    '.fvm',
    'Pods',
    '.gradle',
    'node_modules'
  };
  for (final entity in root.listSync(recursive: true, followLinks: false)) {
    final rel = p.relative(entity.path, from: root.path);
    if (p.split(rel).any(skip.contains)) continue;
    if (entity is File) {
      File(p.join(target.path, rel))
        ..createSync(recursive: true)
        ..writeAsBytesSync(entity.readAsBytesSync());
    }
  }
  return target;
}

/// A prompter that records what it is asked. Subclasses decide the answer.
abstract class FakePrompter implements Prompter {
  final asked = <String>[];
  final notes = <String>[];
  final headings = <String>[];

  String? answerFor(String message);

  @override
  bool get interactive => true;

  @override
  bool get inputEnded => false;

  @override
  void heading(String text) => headings.add(text);

  @override
  void note(String text, {bool important = false}) => notes.add(text);

  @override
  String ask(String message, {String? defaultValue, AnswerCheck? check}) {
    asked.add(message);
    final given = answerFor(message);
    final answer =
        given == null || given.isEmpty ? (defaultValue ?? '') : given;
    final problem = check?.call(answer);
    if (problem != null)
      throw StateError('scripted answer "$answer" rejected: $problem');
    return answer;
  }

  @override
  String choose(String question, List<PromptChoice> choices,
      {required String defaultValue}) {
    final answer = ask(question, defaultValue: defaultValue);
    return choices.any((c) => c.value == answer) ? answer : defaultValue;
  }

  @override
  bool yesNo(String question, {required bool defaultYes}) =>
      ask(question, defaultValue: defaultYes ? 'y' : 'n')
          .toLowerCase()
          .startsWith('y');
}

/// Answers questions from a list; an empty answer (or none left) takes the question's default.
class ScriptedPrompter extends FakePrompter {
  ScriptedPrompter(this.answers,
      {this.interactive = true, this.inputEnded = false});

  final List<String> answers;
  @override
  final bool interactive;
  @override
  final bool inputEnded;

  @override
  String? answerFor(String message) =>
      answers.isEmpty ? null : answers.removeAt(0);
}

/// Answers by a fragment of the question; every other question takes its default.
class KeyedPrompter extends FakePrompter {
  KeyedPrompter([this.byFragment = const {}]);

  final Map<String, String> byFragment;

  @override
  String? answerFor(String message) {
    for (final e in byFragment.entries) {
      if (message.contains(e.key)) return e.value;
    }
    return null;
  }
}

/// Records the commands instead of running them.
class FakeCommands implements CommandRunner {
  FakeCommands({
    this.installed = const {'git', 'fvm', 'flutter', 'java', 'pod'},
    this.outputs = const {},
    this.exitCodes = const {},
  });

  final Set<String> installed;

  /// Output per `command arg arg`, null when absent (the command failed).
  final Map<String, String> outputs;

  /// Exit code per command name; 0 when absent.
  final Map<String, int> exitCodes;

  final runs = <List<String>>[];
  final directories = <String?>[];

  @override
  Future<bool> exists(String command) async => installed.contains(command);

  @override
  Future<String?> output(String command, List<String> args) async =>
      outputs['$command ${args.join(' ')}'];

  @override
  Future<int> run(String command, List<String> args,
      {String? workingDirectory}) async {
    runs.add([command, ...args]);
    directories.add(workingDirectory);
    return exitCodes[command] ?? 0;
  }
}

/// Runs [body] and returns everything it printed.
Future<String> printed(Future<void> Function() body) async {
  final out = StringBuffer();
  await runZoned(body,
      zoneSpecification:
          ZoneSpecification(print: (_, __, ___, line) => out.writeln(line)));
  return out.toString();
}
