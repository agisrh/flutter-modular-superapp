import 'dart:io';

void printUsage() {
  stdout.writeln('''
Usage:
  dart run tool/feature_cli/bin/feature.dart add <name> [options]
  dart run tool/feature_cli/bin/feature.dart remove <name> [--dry-run] [--force]
  dart run tool/feature_cli/bin/feature.dart doctor

Options for add:
  --title <text>           Menu title (required if non-interactive or non-terminal)
  --subtitle <text>        Menu subtitle (optional)
  --description <text>     Menu description (optional)
  --icon <name>            Solar icon name (default: widget2)
  --color <hex>            Card color 6-digit hex (default: 2563EB)
  --access <type>          Access level: public or permission (default: permission)
  --order <number>         Menu display order (default: next available +10)
  --no-menu                Skip menu creation completely
  --api-host               Feature uses a dedicated API host
  --api-url <flavor>=<url> Per-flavor base URL (repeatable)
  --api-auth <type>        Auth scheme: session, static, or none
  --api-token-define <NAME> Token define for static auth (default: <NAME>_API_TOKEN)
  --api-header <name>      Custom header name for auth
  --api-prefix <text>      Custom prefix for auth header
  --seed                   Generate demo module with config seeding
  --dry-run                Preview actions without modifying disk
''');
}
