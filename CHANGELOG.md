# Changelog

All notable changes to this project are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project uses
[Semantic Versioning](https://semver.org/).

## [Unreleased]

### Fixed

- The app crashed at startup with `ApiAuth is not registered inside GetIt` after the dependency injection code was generated:
  `injectable` asked GetIt for the optional constructor parameters of `CoreAuthInterceptor`. They are ignored now, and a test builds
  the generated wiring for every flavor.
- Android did not build: `app/build.gradle.kts` used `java.util.Properties`, which Kotlin DSL reads as the `java` project extension
  (`Unresolved reference: util`). It imports `java.util.Properties` now.
- `melos run setup` (and so the wizard's first setup) only resolved the dependencies of `tool/feature_cli`. `tool/size_check` and
  `tool/setup` are resolved too, so their tests no longer show errors in the editor.
- `melos run format`, part of `melos run check`, failed on the template itself. The sources are formatted now at 100 columns (set
  in `analysis_options.yaml`, so every package and the editor agree), and the export formats them every time.
- The template no longer ships `ios/Podfile.lock`. It pinned Firebase pods older than the plugins need, so the first iOS build
  failed with `CocoaPods's specs repository is too out-of-date`. The lock file is created by the first `pod install`.

### Added

- Install wizard: on macOS it offers `pod repo update` after the first setup, because the first iOS build needs a recent
  CocoaPods spec index.
- VS Code run configurations: `.vscode/launch.json` (debug, profile and release for development, staging and production, with the
  flavor, entry point and run config of each), `.vscode/settings.json` (project Flutter SDK) and `.vscode/extensions.json`. The rest
  of `.vscode` stays ignored.
- Install wizard, interactive terminal: menus with arrow keys, an editable input, colors and answered questions folded into one
  line (like the Laravel installer), with a short explanation before each question. Pipes, scripts and `--plain` get plain
  lines. Ctrl+C cancels before anything is written and leaves the terminal as it was.
- Install wizard checks your computer first (Git, Flutter or FVM, Java, and Xcode and CocoaPods on macOS) and says what to do
  about anything missing.
- Install wizard asks for the license (`proprietary`, `mit`, `none` or `keep`) and the copyright holder, writes the license and
  resets the changelog (`--license`, `--license-holder`).
- Install wizard can point Git away from the template (`--git-remote`, `--fresh-git`); it asks before it touches the history
  or the remote and never commits.
- Install wizard takes the ids of an app that already exists in the stores (`--android-id`, `--ios-id`) and uses the right one
  for each platform, including the `flutterfire` commands.
- Install wizard can run the first setup (project Flutter SDK through FVM, `melos run setup`) at the end (`--run-setup`).
- Install wizard: Firebase has three modes. `later` (default) keeps Firebase with placeholder files so the app builds, `now`
  asks for the Firebase project ids and runs `flutterfire configure` per flavor after an explicit yes (or `--run-flutterfire`),
  and `none` removes Firebase. New flags: `--firebase [now|later|none]`, `--firebase-project-<flavor>`, `--run-flutterfire`.

### Fixed

- The staging flavor failed at startup because no `AppLogger` was registered for it; staging now uses `ProductionLogger`.
- A text replacement in the export turned the word `snippet` into `susernameet` in the feature CLI (`markers.dart`,
  `registration.dart`); the parameters are named `snippet` again.
- `core_storage` writes the session tokens to the keystore in order and logs a failed write, starts signed out when the
  keystore cannot be read, and no longer lets a pending write undo a logout. It now has tests.

### Changed

- `flutter_launcher_icons` is a dev dependency of the app.
- The template Home is a simple base: an app bar and a two-column grid of the available features, with loading, empty and
  error states. The bottom tabs, device health card, grid or list switch and notched cards are gone. The package is owned by this
  repository and is no longer synced from other projects.
- The Firebase mode `none` of the install wizard also removes the `google-services` Gradle plugin and the iOS build phase that
  copies `GoogleService-Info.plist`, so no Firebase config file is needed.
- The wizard is started with `dart run tool/setup/bin/setup.dart`. The `init` Melos script is removed because Melos does not
  pass keyboard input to scripts, so the interactive questions never reached the wizard.

## [0.1.0] - 2026-11-13

First release of the modular super app starter. It replaces the earlier template contents with an audited feature platform.

### Added

- **Feature CLI** (`tool/feature_cli`): `feature add`, `feature remove` and `doctor`. `add` scaffolds a package, registers it
  in `app_modules.dart`, the app `pubspec.yaml` and demo mode, and writes the menu entry and translations. Menu metadata
  (title, subtitle, description, icon, color, access, order) is passed by flag or asked interactively; `--no-menu` skips it.
  API service flags and prompts register a feature-specific backend. `remove` undoes every registration.
- **Install wizard** (`tool/setup`): app name, Dart package, organization id, UI kit, login identifier,
  Firebase, API envelope, demo mode and base URL per flavor. Flags skip questions, `--defaults` runs unattended, and a
  customized clone is refused unless `--force` is given.
- **Feature modules**: a `FeatureModule` contract (routes, delegates, redirect, menu entry, API services) that `main_app`
  composes, so adding or removing a feature never touches shared code by hand.
- **Home menu**: `FeatureMenuRegistry` with `MenuAccess` (`public` or `permission`), grid and list modes, and empty and
  error states.
- **Demo mode**: modular per-feature installers with JSON fixtures, demo accounts, empty and error scenarios, and an
  envelope that follows the active API format.
- **API layer**: `ApiAuth` with bearer and custom-header schemes, session and static token sources, per-service tokens,
  token refresh (only 400, 401 and 403 end the session), per-service clients and `ApiEnvelope` presets (`standard`, `raw`).
- **UI kit abstraction**: `core_ui` `App*` wrappers over `tecta_ui` or Material, selected by one export, plus shared empty
  states and Solar icons.
- **Login identifier**: `LoginIdentifier` (`email` or `username`) decides the login field label, keyboard, validation and
  request key. The template defaults to `email`.
- **Flavors**: `development`, `staging` and `production` with run configs, launcher icons, Melos scripts and a dynamic
  Android application id read from `android/app-config.properties`.
- **Config hardening**: release builds fail fast on a non-https `BASE_URL`, a mismatched `FLAVOR` or a missing
  `LOCAL_STORAGE`.
- **Guard rails**: a 300-line file limit (`melos run check:size`) and a language check in `doctor` that keeps code, docs and
  commits in English.
- **Documentation**: a rewritten README, `AGENTS.md` and twelve developer guides under `docs/guides`.
- **Firebase as an option** (`core_firebase`): Firebase initialization, push notifications and a Crashlytics reporter live in one
  package, the only one that depends on Firebase. `core_api` keeps a `CrashReporter` interface that is a no-op by default.
  Choosing no Firebase in the wizard removes the package, its dependency and its init lines, so the app builds with no
  Firebase package.
- MIT license.

### Changed

- The iOS bundle id and display name live in `ios/Flutter/AppConfig.xcconfig`. The Xcode project reads them from there, so the
  install wizard does not edit `project.pbxproj`.
- The git-ignored `firebase_options_*.dart` files live in `packages/core/core_firebase/lib/src/`; `doctor` reports them when missing.
- Feature CLI templates are read from disk only and the CLI is split into small files with tests.
- Core packages reorganized: error and failure types live in `core_api`, and `CoreApiService` has one construction path.
- Large test files and the long developer guide were split into focused files.

### Removed

- Company-specific assets, example features, Firebase configuration files and private package dependencies.
- The unused `core_utils` package, the unused `firebase_analytics` dependency and dead code.
- Generated Melos overrides and package-level lock files are no longer tracked; only the app and the tools keep a lock file.

[Unreleased]: https://github.com/agisrh/flutter-modular-superapp/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/agisrh/flutter-modular-superapp/releases/tag/v0.1.0
