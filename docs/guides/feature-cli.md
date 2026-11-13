# Feature CLI: add and remove features

```bash
# Add a new feature package interactively (prompts for menu metadata in terminal):
dart run melos run feature:add -- <name>

# Non-interactive / scripted with flags:
dart run melos run feature:add -- <name> --title "Orders" --subtitle "Monitoring" --icon box --color 2563EB

# Skip menu completely (e.g. background feature or non-launcher module):
dart run melos run feature:add -- <name> --no-menu

# Or with --seed if the feature needs form autofill / demo config:
dart run melos run feature:add -- <name> --seed
```

### Menu metadata and interactive mode

When run in an interactive terminal without menu flags, `feature:add` prompts for menu fields in sequence. Any field already specified via flags is not asked again. If run in a non-terminal environment without `--title` (and without `--no-menu`), it exits with an error requesting `--title` or `--no-menu`.

| Field | Flag | Default | Notes |
|---|---|---|---|
| Title | `--title <text>` | *(required)* | Menu title, stored in `<name>MenuTitle` ARB key |
| Subtitle | `--subtitle <text>` | `""` | Optional subtitle shown under the title on the Home tile (`<name>MenuSubtitle`) |
| Description | `--description <text>` | `""` | Optional description; the template Home does not show it, a custom layout can (`<name>MenuDescription`) |
| Icon | `--icon <name>` | `widget2` | Valid icon name in `SolarIcons` (`solar_iconkit`) |
| Color | `--color <hex>` | `2563EB` | 6-digit hex color with or without `#` |
| Access | `--access <type>` | `permission` | `permission` (requires backend check) or `public` |
| Order | `--order <num>` | Largest + 10 | Display sequence on Home dashboard |
| No Menu | `--no-menu` | `false` | Skips `menuEntry` and demo permissions completely |

### Menu localization in ARB

Menu texts (`title`, `subtitle`, `description`) are saved in `lib/l10n/<name>_id.arb` under keys `{{name}}MenuTitle`, `{{name}}MenuSubtitle`, and `{{name}}MenuDescription`.
The English ARB (`lib/l10n/<name>_en.arb`) is prefilled with a copy of the text you entered so the app compiles immediately; translate it later.

### Modifying menu metadata later

- **Copy / text:** Edit `<name>MenuTitle`, `<name>MenuSubtitle`, `<name>MenuDescription` in `lib/l10n/<name>_id.arb` and `lib/l10n/<name>_en.arb`, then run `dart run melos run gen:all`.
- **Icon, color, order, access:** Edit `menuEntry` in `packages/features/<name>/lib/src/<name>_module.dart`.
- **Demo permission:** Update `permissions` in `packages/dev/demo_mode/lib/src/modules/<name>/<name>_demo_module.dart`.

### API service options and dedicated host configuration

When a feature communicates with a dedicated backend host or external subsystem instead of the global `BASE_URL`, `feature:add` can scaffold its `ApiServiceSpec` automatically. Supplying `--api-url`, `--api-auth`, or `--api-header` automatically enables dedicated API host generation.

In an interactive terminal without API flags, `feature:add` prompts:
`Use a separate API host for this feature? (y/N)`
If answered yes (or if `--api-host` is passed), it prompts for per-flavor URLs, the required `auth` policy, and token define (if `static`). Fields already supplied via flags are skipped. In non-terminal mode, `--api-auth` is mandatory whenever a dedicated host is requested.

| Field / Option | Flag | Default | Notes |
|---|---|---|---|
| Dedicated host | `--api-host` | `false` | Enables API service specification for the feature |
| Per-flavor URL | `--api-url <flavor>=<url>` | *(optional)* | Repeatable per flavor (e.g. `development`, `production`). `production` requires `https`. Empty URL falls back to global `BASE_URL` |
| Auth policy | `--api-auth <type>` | *(required)* | **Must be explicitly chosen:** `session`, `static`, or `none`. No default |
| Token define | `--api-token-define <NAME>` | `<NAME>_API_TOKEN` | Only for `static` auth. Uppercase alphanumeric + underscores |
| Header name | `--api-header <name>` | *(standard Bearer)* | Custom HTTP token header name (only for `session` or `static`) |
| Header prefix | `--api-prefix <text>` | *(standard Bearer)* | Custom prefix preceding the token (e.g. `Token` or `Bearer`) |

### Example CLI commands for API services

```bash
# Add a feature with dedicated host using shared session token:
dart run melos run feature:add -- reports --title "Reports" \
  --api-url development=https://reports-dev.example.test \
  --api-url production=https://reports.example.test \
  --api-auth session

# Add a feature using static token authentication and custom header:
dart run melos run feature:add -- partner --title "Partner Integration" \
  --api-url development=https://partner-dev.example.com \
  --api-url production=https://api.partner.com \
  --api-auth static \
  --api-token-define PARTNER_API_TOKEN \
  --api-header X-Partner-Key

# Add an unauthenticated public feature:
dart run melos run feature:add -- tracking --title "Public Tracking" \
  --api-url development=https://tracking-dev.example.com \
  --api-url production=https://tracking.example.com \
  --api-auth none
```

### What is generated when using a dedicated API host

1. **`packages/features/<name>/lib/src/config/<name>_api.dart`:**
   Declares a `const <name>Api = ApiServiceSpec(...)` with flavor URLs, `baseUrlOverride: String.fromEnvironment('<NAME>_BASE_URL')`, and the chosen `ApiAuthSpec`.
2. **`packages/features/<name>/lib/src/<name>_module.dart`:**
   Imports `<name>_api.dart` and overrides `apiServices => const [<name>Api];`.
3. **`packages/features/<name>/lib/src/data/datasources/<name>_remote_datasource.dart`:**
   Injects `@Named('<name>') this._api` instead of the default unnamed `CoreApiService`.

Features without a dedicated API host do not generate `<name>_api.dart`, keep the default unnamed datasource injection, and remain completely identical to the standard scaffold.

### Configuring static tokens via `apps/main_app/configs/<flavor>.json`

Static tokens must never be hardcoded into version-controlled Dart files. Instead:
1. Open your local (git-ignored) run configs in `apps/main_app/configs/development.json` and `production.json`.
2. Add the token key configured by `--api-token-define`:
   ```json
   {
     "FLAVOR": "development",
     "BASE_URL": "http://localhost:8080",
     "LOCAL_STORAGE": "dev_box",
     "PARTNER_API_TOKEN": "my-secret-token"
   }
   ```
3. Run `dart run tool/feature_cli/bin/feature.dart doctor` to verify configuration. `doctor` scans all `*_api.dart` files for `token: String.fromEnvironment('NAME')` and warns if the define is missing from any existing `<flavor>.json` configuration file.

What `feature:add` does automatically:
- Creates `packages/features/<name>/` with Clean Architecture layout (`domain/`, `data/`, `presentation/`, `di/`, `l10n/`, and test helpers).
- Creates `packages/dev/demo_mode/lib/src/modules/<name>/` (`<name>_demo_module.dart`, mock handlers, JSON fixtures, tests).
- Automatically registers the feature into:
  - `apps/main_app/lib/app_modules.dart` (import and module instantiation).
  - `apps/main_app/pubspec.yaml` (package dependency).
  - `packages/dev/demo_mode/lib/src/demo_modules.dart` (demo import and demo module instantiation).
  - `packages/dev/demo_mode/pubspec.yaml` (dependency, if `--seed`).

To preview the files and registrations without touching disk, pass `--dry-run`:
```bash
dart run melos run feature:add -- <name> --dry-run
```

> **Note:** The CLI tool only scaffolds files and updates registration markers; it does **not** execute `bootstrap` or code generation automatically. It prints the next steps to run.

## Bootstrap and generate code

```bash
dart run melos bootstrap
dart run melos run gen:all
```
This resolves dependencies, links local packages, and generates localization files and dependency injection registries (`*.config.dart`, `*.g.dart`).

## Implement business logic

Replace the generated placeholders with your feature's actual requirements:
- **Domain:** Entities, use cases, and repository interfaces.
- **Data:** Models (`fromJson`/`toJson`), remote data sources, and repository implementations.
- **Presentation:** Blocs, pages, and routes.
- **Demo Mode:** Mock responses and fixtures in `packages/dev/demo_mode/lib/src/modules/<name>/`.

## Verify

```bash
dart run melos run lint
dart run melos run test
```
