/// The text printed for an unknown option.
const optionsUsage = '''
Usage: dart run tool/setup/bin/setup.dart [options]

  --app-name <text>        Display name of the app
  --package <name>         Dart package name (lower snake_case); default derived from the app name
  --org <reverse.domain>   Organization id, for example com.acme (application id = org + package)
  --ui-kit <tecta|material>   Default: tecta
  --firebase [now|later|none]  Firebase: now connects your projects with flutterfire, later keeps it with
                           placeholder files (default), none removes it. A bare --firebase means now.
  --no-firebase            Same as --firebase none
  --firebase-project-<flavor> <id>  Firebase project id of a flavor (with --firebase now)
  --run-flutterfire        Run flutterfire without asking (otherwise each flavor is confirmed)
  --login-identifier <email|username>  What users type to sign in (default: email)
  --envelope <standard|raw>   API response format (default: standard)
  --demo-mode / --no-demo-mode  Demo mode in the development flavor (default: on)
  --base-url-development <url>, --base-url-staging <url>, --base-url-production <url>
  --android-id <id>, --ios-id <id>  Ids of an app that already exists in the stores (default: org + package)
  --license <proprietary|mit|none|keep>  License of the project (default: proprietary)
  --license-holder <name>  Copyright holder written into the license (default: the app name)
  --git-remote <url>       Point origin at your own repository instead of the template's
  --fresh-git              Delete the template's Git history and start a new repository
  --run-setup / --no-run-setup  Run the first setup (SDK, dependencies, code generation, doctor) at the end
  --defaults               Do not ask; use the defaults for everything not given
  --plain                  Plain lines, no arrow keys or colors
  --force                  Run even if the clone is already customized
  --repo-root=<path>       Repository root (default: the current repository)
''';
