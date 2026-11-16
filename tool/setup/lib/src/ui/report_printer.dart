import '../steps/step.dart';
import 'ansi.dart';

/// Prints the banner and the result of a run: what was done, what to check and what to do next.
class ReportPrinter {
  const ReportPrinter(this.ansi, this.write);

  final Ansi ansi;
  final void Function(String) write;

  void banner() => write(
      '\n${ansi.bold(ansi.cyan('◆ Flutter Modular Super App'))} ${ansi.dim('· install wizard')}\n'
      '${ansi.dim('Answer a few questions and your clone becomes your own app. Press Ctrl+C at any time; nothing is written until you have answered.')}\n\n');

  void report(SetupReport report) {
    write('\n${ansi.bold(ansi.green('✔ Done'))}\n');
    for (final line in report.changes) {
      write('  ${ansi.green('✔')} $line\n');
    }
    if (report.warnings.isNotEmpty) {
      write('\n${ansi.bold(ansi.yellow('▲ Check'))}\n');
      for (final line in report.warnings) {
        write('  ${ansi.yellow('▲')} $line\n');
      }
    }
    if (report.nextSteps.isNotEmpty) {
      write('\n${ansi.bold(ansi.cyan('→ Next steps'))}\n');
      for (final line in report.nextSteps) {
        write('  ${ansi.cyan('→')} $line\n');
      }
    }
  }
}
