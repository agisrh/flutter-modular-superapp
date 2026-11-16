# Flutter Modular Super App

A Flutter super app starter built as a [Melos](https://melos.invertase.dev/) monorepo. Features are independent packages
that you add or remove with one command, and a setup wizard turns a fresh clone into your own app in a few minutes.

- **Feature CLI**: scaffold a feature, register it in the app and in demo mode, or remove it again cleanly.
- **Install wizard**: app name, package, organization id, UI kit, login identifier, Firebase, API envelope and base URLs.
- **Demo mode**: run the whole app against in-app fixtures, including empty and error states, with no backend.
- **Three fixed flavors**: `development`, `staging` and `production`, each with its own run config and application id.
- **Pluggable API layer**: bearer or custom-header auth, per-service tokens, token refresh and swappable response envelopes.
- **Switchable UI kit**: one `core_ui` wrapper layer over either `tecta_ui` or Material.
- **Clean Architecture** per feature with `get_it` and `injectable`, plus guard rails: a 300-line file limit, an English-only
  code check and a `doctor` command.

## Quick start

You need the [prerequisites](#prerequisites) first.

```bash
git clone git@github.com:agisrh/flutter-modular-superapp.git my_app
cd my_app
dart pub get --directory tool/setup
dart run tool/setup/bin/setup.dart   # the install wizard: a few questions, then it sets the project up
dart run melos run dev               # run the development flavor
```

The wizard checks your computer first, asks about your app, then installs the project's Flutter SDK (through FVM),
fetches the dependencies, generates code and runs `doctor` if you let it. See [Customize your clone](#customize-your-clone).

The development config enables demo mode, so the app starts without a backend. The login form is prefilled with the demo
account; see the [demo mode guide](docs/guides/demo-mode.md).

## Prerequisites

| Tool | Notes |
| :--- | :--- |
| Flutter | `3.47.8`, pinned in `apps/main_app/.fvmrc`. |
| [FVM](https://fvm.app) | Recommended: `dart pub global activate fvm`. |
| Melos | `dart pub global activate melos`; make sure the pub cache `bin` folder is on your `PATH`. |
| Xcode and CocoaPods | macOS only, for iOS builds. |
| Firebase CLI and `flutterfire_cli` | Only when you enable Firebase. |

Run `dart run melos run doctor` at any time to check the toolchain, generated code and local files.

## Customize your clone

Run the wizard once on a fresh clone. Without flags it asks every question; with flags it only asks what is missing. Run it
directly, as below, and not through `melos run`: Melos does not pass keyboard input to the scripts it starts.

In a terminal the questions are menus: move with the arrow keys, press Enter to choose, and every answered question folds
into one line. Each question explains what an answer means. Press Ctrl+C at any time; nothing is written before the last
question. Pipes, scripts and `--plain` get plain lines instead.

It goes through these steps, in order: check your computer (Git, Flutter or FVM, Xcode, CocoaPods, a JDK), ask about your
app (name, package, organization id, store ids if the app already exists, UI kit, backend URLs, login, Firebase, license,
demo mode), edit the files, point Git away from the template (only after you say yes), configure Firebase if you chose
`now`, and finally run the first setup. Nothing outside this folder changes without a yes.

```bash
dart pub get --directory tool/setup
dart run tool/setup/bin/setup.dart

# non-interactive
dart run tool/setup/bin/setup.dart --defaults \
  --app-name "Acme Ops" --org com.acme --ui-kit material \
  --login-identifier email --base-url-production https://api.acme.com
```

| Flag | Meaning | Default |
| :--- | :--- | :--- |
| `--app-name` | Display name of the app. | asked |
| `--package` | Dart package name (lower snake_case). | derived from the app name |
| `--org` | Organization id; application id is `<org>.<package>`. | `com.example` |
| `--ui-kit` | `tecta` or `material`. | `tecta` |
| `--login-identifier` | `email` or `username`: sets the login field, keyboard, validation and request key. | `email` |
| `--envelope` | `standard` or `raw` API response format. | `standard` |
| `--firebase [now\|later\|none]` | Firebase for push notifications and Crashlytics. `now` registers your apps with `flutterfire` (asks before each flavor), `later` keeps Firebase with placeholder files so the app builds, `none` removes the `core_firebase` package, every Firebase dependency and the native hooks. `--no-firebase` is `none`, a bare `--firebase` is `now`. | `later` |
| `--firebase-project-<flavor>` | Firebase project id of a flavor, used by `now`. | asked |
| `--run-flutterfire` | Run `flutterfire` without asking. Without it every flavor is confirmed first. | off |
| `--demo-mode` / `--no-demo-mode` | Demo mode in the development flavor. | on |
| `--base-url-<flavor>` | Base URL per flavor; production must be https. | example URLs |
| `--android-id`, `--ios-id` | The ids of an app that already exists in Google Play or the App Store, as they are in the stores. | org + package |
| `--license` | `proprietary`, `mit`, `none` or `keep` the template's. Also resets `CHANGELOG.md`. | `proprietary` |
| `--license-holder` | Copyright holder written into the license. | the app name |
| `--git-remote <url>` | Point `origin` at your own repository instead of the template's. | asked |
| `--fresh-git` | Delete the template's Git history and start a new repository. | off |
| `--run-setup` / `--no-run-setup` | Run the first setup (SDK, dependencies, code generation, doctor) at the end. | asked |
| `--plain` | Plain lines: no arrow keys or colors. | off |
| `--defaults`, `--force` | Do not ask; run on an already customized clone. | |

The wizard renames the package, writes the app identity (`apps/main_app/android/app-config.properties` for Android and
`apps/main_app/ios/Flutter/AppConfig.xcconfig` for iOS; both add the `.dev` and `.stg` suffixes themselves), writes the run
configs and prints the next steps. It refuses to run twice unless you pass `--force`. Open the iOS project in Xcode once,
set your signing team and check the three schemes. If the app already exists in a store, give its ids with `--android-id`
and `--ios-id` (or answer yes to the store question): they cannot be changed after release.

## Project layout

```text
apps/
  main_app/              App entry points (main_dev, main_stg, main_prd), routing and DI composition
packages/
  core/
    core_api/            HTTP client, auth schemes, response envelopes, per-service clients
    core_config/         Environment values and validation (fails fast in release builds)
    core_storage/        Session and settings storage
    core_firebase/       Firebase init, push notifications and Crashlytics (optional, the only Firebase dependency)
    core_ui/             App* components over the selected UI kit, theme, empty states
  features/
    auth/                Login, session redirect, configurable login identifier
    home/                Dashboard and the permission-aware menu
  dev/
    demo_mode/           Mock API, fixtures and demo scenarios
  shared/
    shared_models/       Entities shared across features
    shared_test/         Test helpers
tool/
  feature_cli/           feature add | remove | doctor
  setup/                 The install wizard
  size_check/            300-line file limit
docs/guides/             Developer guides
```

Every feature package follows the same layers: `presentation/` (pages, blocs), `domain/` (entities, use cases, repository
contracts), `data/` (data sources, models, repository implementations), `di/` and `l10n/`. A feature exposes a
`FeatureModule` with its routes, menu entry and API services; `main_app` only composes modules. `auth` is the reference
implementation. Read [architecture and rules](docs/guides/architecture-and-rules.md) before your first feature.

## Flavors and run configs

Each flavor has a git-ignored config in `apps/main_app/configs/<flavor>.json`; `example.json` shows the keys:

```json
{
  "FLAVOR": "development",
  "FIREBASE_ENABLED": false,
  "BASE_URL": "https://api.example.test",
  "LOCAL_STORAGE": "app_dev_box",
  "DEMO_MODE": true,
  "CRASHLYTICS_ENABLED": false
}
```

The wizard writes all three files. In release builds the app validates the config and refuses to start with a non-https
`BASE_URL`, a mismatched `FLAVOR` or a missing `LOCAL_STORAGE`.

| Flavor | Application id | Run | Build |
| :--- | :--- | :--- | :--- |
| development | `<id>.dev` | `melos run dev` | `melos run build:apk:dev` |
| staging | `<id>.stg` | `melos run stg` | `melos run build:apk:stg` |
| production | `<id>` | `melos run prd` | `build:apk:prd`, `build:aab:prd`, `build:ipa:prd` |

In VS Code open **Run and Debug** and pick a configuration such as "Development (debug)": `.vscode/launch.json` has debug,
profile and release for every flavor, and `.vscode/settings.json` points the Dart extension at the project Flutter SDK. In another IDE,
run `apps/main_app/lib/entries/main_<dev|stg|prd>.dart` with the matching `--flavor` and
`--dart-define-from-file=configs/<flavor>.json`.

## Add and remove features

```bash
dart run melos run feature:add -- orders --title "Orders" --subtitle "Monitoring" --icon box --color 2563EB
dart run melos run feature:remove -- orders
dart run melos run doctor
```

`feature:add` creates the package, registers it in `app_modules.dart`, the app `pubspec.yaml` and demo mode, and adds its
menu entry and translations. Without menu flags in a terminal it asks for the title (required), subtitle, description, icon,
color and access (`public` or `permission`). Use `--no-menu` for features that do not launch from Home. `feature:remove`
undoes all of it, and `doctor` also checks the toolchain, generated DI, local files and the language rule.

Guides: [feature CLI](docs/guides/feature-cli.md), [adding a feature](docs/guides/adding-a-feature.md),
[feature package](docs/guides/feature-package.md), [menu entries](docs/guides/menu-entries.md),
[wiring and removal](docs/guides/wiring-and-removal.md).

## Demo mode

With `DEMO_MODE=true`, API calls are answered from fixtures in `packages/dev/demo_mode`, so every screen works offline and the
empty and error states can be tried on purpose. Demo accounts and scenarios, how to add fixtures for a new feature and how the
envelope is matched are in the [demo mode guide](docs/guides/demo-mode.md).

## API, auth and response formats

- `CoreApiService` calls the primary backend at `BASE_URL`. A feature with a dedicated backend declares an
  `ApiServiceSpec` with its own base URL and auth; see [API services](docs/guides/api-services.md).
- Auth schemes cover bearer tokens and custom headers, session or static token sources and refresh. Only 400, 401 and 403
  from the refresh call log the user out; network errors keep the session.
- `ApiEnvelope` adapts the response shape. `StandardEnvelope` expects `{success, code, message, data, errors, meta}`;
  `RawEnvelope` treats the body as the data and uses the HTTP status. Details in
  [API envelope and auth](docs/guides/api-envelope-and-auth.md).

## Firebase

Firebase lives only in `packages/core/core_firebase`, and the wizard offers three ways to set it up:

- **later** (default): the package stays and git-ignored placeholder files (no keys) let the app build and run. When your
  Firebase projects exist, run the `flutterfire configure` command the wizard printed for each flavor, then set
  `FIREBASE_ENABLED` to `true` in `apps/main_app/configs/<flavor>.json` (and `CRASHLYTICS_ENABLED` for production).
- **now**: the wizard asks for the Firebase project id of each flavor, checks that the Firebase CLI, `flutterfire` and your
  login are in place, and runs `flutterfire configure` once per flavor after you confirm it. Registering apps changes your
  Firebase project, so nothing runs without an explicit yes (or `--run-flutterfire`). Anything it cannot run stays on
  the list of next steps, and the placeholders keep the project building.
- **none**: `core_firebase`, its dependency, its init lines, the `google-services` Gradle plugin and the iOS build phase that
  copies `GoogleService-Info.plist` are removed. The app builds with no Firebase package. This cannot be added back by the
  wizard later, so pick `later` if you are unsure.

`core_api` only knows a small `CrashReporter` interface, so features never import Firebase.

## UI kit

Features use `App*` components from `core_ui` and never import a kit directly. The kit is selected by one export in
`packages/core/core_ui/lib/src/kit/kit.dart`; the wizard does it for you. See the [UI kit guide](docs/guides/ui-kit.md).

## Everyday commands

Run them with `dart run melos run <script>`; `dart run melos run` alone lists every script with its description.

| Script | What it does |
| :--- | :--- |
| `setup` | First-time setup: bootstrap, `gen:all`, `doctor`. |
| `doctor` | Toolchain, generated DI code and git-ignored local files. |
| `gen` / `gen:watch` / `gen:l10n` / `gen:all` | `build_runner` and `flutter gen-l10n`. |
| `dev` / `stg` / `prd` | Run a flavor. |
| `lint` / `format` / `format:fix` / `fix` | Analyze, check or apply formatting, apply `dart fix`. |
| `check:size` | Fails when a source, template or Markdown file is over 300 lines. |
| `test` / `test:coverage` | Run tests in every package. |
| `check` | `lint`, `format`, `check:size` and `test`: run it before you push. |
| `clean` / `clean:all` / `ios:pods` | Remove build artifacts, rebuild, reinstall pods. |

## Quality rules

- Files stay under 300 lines; `check:size` enforces it. Code is formatted with `dart format` at 100 columns (`melos run format:fix`).
- Code, comments, tests, docs and commit messages are in English. Only translation files such as `*_id.arb` may use another
  language, and `doctor` checks it.
- Generated files (`*.config.dart`) are git-ignored: run `melos run gen` after switching branches or changing DI.
- Read [AGENTS.md](AGENTS.md) for the working rules and [testing and release](docs/guides/testing-and-release.md) for
  verification and release steps.

## Troubleshooting

| Symptom | Fix |
| :--- | :--- |
| Build runner reports conflicting outputs | `dart run melos run gen` (it deletes conflicting outputs). |
| Imports do not resolve in the IDE | `dart run melos bootstrap`, then restart the Dart analysis server. |
| IDE uses the wrong Flutter SDK | Point it at `apps/main_app/.fvm/flutter_sdk`. |
| DI error or form not prefilled in demo | Stale generated code: `melos run gen` and a full restart, not hot reload. |
| iOS: `CocoaPods's specs repository is too out-of-date` | `pod repo update` (the wizard offers it on macOS), then run again. |
| CocoaPods errors on iOS | `brew install cocoapods`, then `melos run ios:pods`. |
| Anything else odd | `dart run melos run doctor`, then read [pitfalls](docs/guides/pitfalls.md). |

## Documentation

| Guide | Topic |
| :--- | :--- |
| [Architecture and rules](docs/guides/architecture-and-rules.md) | How the pieces fit and the checklist for changes. |
| [Adding a feature](docs/guides/adding-a-feature.md) | End-to-end walkthrough with demo mode. |
| [Feature CLI](docs/guides/feature-cli.md) | `feature:add`, `feature:remove` and menu metadata flags. |
| [Feature package](docs/guides/feature-package.md) | What each part of a feature package is for. |
| [Menu entries](docs/guides/menu-entries.md) | Home menu metadata and access rules. |
| [Wiring and removal](docs/guides/wiring-and-removal.md) | What the CLI writes, for manual wiring. |
| [API services](docs/guides/api-services.md) | Per-feature backends and tokens. |
| [API envelope and auth](docs/guides/api-envelope-and-auth.md) | Response formats and auth schemes. |
| [Demo mode](docs/guides/demo-mode.md) | Fixtures, accounts and scenarios. |
| [UI kit](docs/guides/ui-kit.md) | `App*` components and kit selection. |
| [Testing and release](docs/guides/testing-and-release.md) | Tests, verification and release. |
| [Pitfalls](docs/guides/pitfalls.md) | Known traps and their fixes. |

## Changelog and license

See [CHANGELOG.md](CHANGELOG.md) for release notes. Released under the [MIT License](LICENSE).
