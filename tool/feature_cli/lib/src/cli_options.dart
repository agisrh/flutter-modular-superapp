import 'dart:io';

class AddOptions {
  AddOptions({
    required this.name,
    this.seed = false,
    this.dryRun = false,
    this.noMenu = false,
    this.title,
    this.subtitle,
    this.description,
    this.icon,
    this.color,
    this.access,
    this.order,
    this.apiHost,
    this.apiUrls = const {},
    this.apiAuth,
    this.apiTokenDefine,
    this.apiHeader,
    this.apiPrefix,
  });

  final String name;
  final bool seed;
  final bool dryRun;
  final bool noMenu;
  final String? title;
  final String? subtitle;
  final String? description;
  final String? icon;
  final String? color;
  final String? access;
  final int? order;
  final bool? apiHost;
  final Map<String, String> apiUrls;
  final String? apiAuth;
  final String? apiTokenDefine;
  final String? apiHeader;
  final String? apiPrefix;

  static AddOptions parse(List<String> args) {
    String? name;
    var seed = false;
    var dryRun = false;
    var noMenu = false;
    String? title;
    String? subtitle;
    String? description;
    String? icon;
    String? color;
    String? access;
    int? order;
    bool? apiHost;
    final apiUrls = <String, String>{};
    String? apiAuth;
    String? apiTokenDefine;
    String? apiHeader;
    String? apiPrefix;

    void parseApiUrl(String raw) {
      final eqIndex = raw.indexOf('=');
      if (eqIndex == -1) {
        stderr.writeln(
            'Error: Invalid --api-url format "$raw". Expected <flavor>=<url>.');
        exit(1);
      }
      final flavor = raw.substring(0, eqIndex);
      final url = raw.substring(eqIndex + 1);
      apiUrls[flavor] = url;
    }

    String readOptionValue(int i, String flag) {
      if (i + 1 >= args.length || args[i + 1].startsWith('-')) {
        stderr.writeln('Error: Option $flag requires an argument.');
        exit(1);
      }
      return args[i + 1];
    }

    for (var i = 0; i < args.length; i++) {
      final arg = args[i];
      if (arg == '--seed') {
        seed = true;
      } else if (arg == '--dry-run') {
        dryRun = true;
      } else if (arg == '--no-menu') {
        noMenu = true;
      } else if (arg == '--title') {
        title = readOptionValue(i++, '--title');
      } else if (arg.startsWith('--title=')) {
        title = arg.substring('--title='.length);
      } else if (arg == '--subtitle') {
        subtitle = readOptionValue(i++, '--subtitle');
      } else if (arg.startsWith('--subtitle=')) {
        subtitle = arg.substring('--subtitle='.length);
      } else if (arg == '--description') {
        description = readOptionValue(i++, '--description');
      } else if (arg.startsWith('--description=')) {
        description = arg.substring('--description='.length);
      } else if (arg == '--icon') {
        icon = readOptionValue(i++, '--icon');
      } else if (arg.startsWith('--icon=')) {
        icon = arg.substring('--icon='.length);
      } else if (arg == '--color') {
        color = readOptionValue(i++, '--color');
      } else if (arg.startsWith('--color=')) {
        color = arg.substring('--color='.length);
      } else if (arg == '--access') {
        access = readOptionValue(i++, '--access');
      } else if (arg.startsWith('--access=')) {
        access = arg.substring('--access='.length);
      } else if (arg == '--order') {
        final rawOrder = readOptionValue(i++, '--order');
        final parsed = int.tryParse(rawOrder);
        if (parsed == null) {
          stderr
              .writeln('Error: Invalid order "$rawOrder". Must be an integer.');
          exit(1);
        }
        order = parsed;
      } else if (arg.startsWith('--order=')) {
        final rawOrder = arg.substring('--order='.length);
        final parsed = int.tryParse(rawOrder);
        if (parsed == null) {
          stderr
              .writeln('Error: Invalid order "$rawOrder". Must be an integer.');
          exit(1);
        }
        order = parsed;
      } else if (arg == '--api-host') {
        apiHost = true;
      } else if (arg == '--api-url') {
        parseApiUrl(readOptionValue(i++, '--api-url'));
      } else if (arg.startsWith('--api-url=')) {
        parseApiUrl(arg.substring('--api-url='.length));
      } else if (arg == '--api-auth') {
        apiAuth = readOptionValue(i++, '--api-auth');
      } else if (arg.startsWith('--api-auth=')) {
        apiAuth = arg.substring('--api-auth='.length);
      } else if (arg == '--api-token-define') {
        apiTokenDefine = readOptionValue(i++, '--api-token-define');
      } else if (arg.startsWith('--api-token-define=')) {
        apiTokenDefine = arg.substring('--api-token-define='.length);
      } else if (arg == '--api-header') {
        apiHeader = readOptionValue(i++, '--api-header');
      } else if (arg.startsWith('--api-header=')) {
        apiHeader = arg.substring('--api-header='.length);
      } else if (arg == '--api-prefix') {
        apiPrefix = readOptionValue(i++, '--api-prefix');
      } else if (arg.startsWith('--api-prefix=')) {
        apiPrefix = arg.substring('--api-prefix='.length);
      } else if (!arg.startsWith('-')) {
        if (name == null) {
          name = arg;
        } else {
          stderr.writeln('Error: Unexpected extra argument "$arg".');
          exit(1);
        }
      } else {
        stderr.writeln('Error: Unknown option "$arg".');
        exit(1);
      }
    }

    if (name == null) {
      stderr.writeln('Error: Missing feature name.');
      stderr.writeln(
          'Usage: dart run tool/feature_cli/bin/feature.dart add <name> [--seed] [--dry-run] [--no-menu] [--title <title>]');
      exit(1);
    }

    return AddOptions(
      name: name,
      seed: seed,
      dryRun: dryRun,
      noMenu: noMenu,
      title: title,
      subtitle: subtitle,
      description: description,
      icon: icon,
      color: color,
      access: access,
      order: order,
      apiHost: apiHost,
      apiUrls: apiUrls,
      apiAuth: apiAuth,
      apiTokenDefine: apiTokenDefine,
      apiHeader: apiHeader,
      apiPrefix: apiPrefix,
    );
  }
}

class RemoveOptions {
  RemoveOptions({
    required this.name,
    this.force = false,
    this.dryRun = false,
  });

  final String name;
  final bool force;
  final bool dryRun;

  static RemoveOptions parse(List<String> args) {
    String? name;
    var force = false;
    var dryRun = false;

    for (final arg in args) {
      if (arg == '--force') {
        force = true;
      } else if (arg == '--dry-run') {
        dryRun = true;
      } else if (!arg.startsWith('-')) {
        if (name == null) {
          name = arg;
        } else {
          stderr.writeln('Error: Unexpected extra argument "$arg".');
          exit(1);
        }
      } else {
        stderr.writeln('Error: Unknown option "$arg".');
        exit(1);
      }
    }

    if (name == null) {
      stderr.writeln('Error: Missing feature name.');
      stderr.writeln(
          'Usage: dart run tool/feature_cli/bin/feature.dart remove <name> [--dry-run] [--force]');
      exit(1);
    }

    return RemoveOptions(
      name: name,
      force: force,
      dryRun: dryRun,
    );
  }
}
