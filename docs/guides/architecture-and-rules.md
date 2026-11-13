# Architecture, rules and checklist

## How the pieces fit

```text
main_app (composition root)
 ├─ app_modules.dart ........ list of FeatureModule, order matters
 ├─ di/injection.dart ....... core DI -> each module's registerDependencies -> DemoMode.install (demo only)
 └─ routes/app_router.dart .. asks every module's redirect(), merges every module's routes

packages/features/<feature> . one package per feature, Clean Architecture
packages/core/core_api ...... CoreApiService (HTTP), ApiResponse envelope, Failure, ErrorHandler
packages/core/core_config ... FeatureModule contract, AppEnv, AppRoutes
packages/dev/demo_mode ...... mock API (interceptor + fixtures), only active when DEMO_MODE=true
```

Request path for a screen: `Page -> Bloc -> UseCase -> Repository -> RemoteDataSource -> CoreApiService`.
In demo mode a Dio interceptor answers the call from in-app fixtures before it reaches
the network, so nothing above the data source knows the difference.

Dependency direction (never reverse it):

```text
main_app -> feature packages -> core packages
main_app -> demo_mode -> feature packages (only to seed autofill) and core_api
feature packages never import demo_mode, and never import each other
```

## Rules to keep

These come from `AGENTS.md`; the review checks them.

- One package per feature with `presentation/`, `domain/`, `data/`, `di/`, `l10n/`.
- A package may import only packages it declares in its own `pubspec.yaml`.
- DI is `get_it` + `injectable`; routing is `go_router`; state is `flutter_bloc`.
- UI uses `App*` components from `core_ui` (`AppButton`, `AppTextField`, `AppSnackbar`,
  `AppEmptyState`) and `solar_iconkit` icons. Features never import `tecta_ui` directly.
  Never set a `fontFamily`, never use `google_fonts`. Read text styles from
  `Theme.of(context).textTheme`.
- Do not add packages unless the task says so.
- Do not touch Firebase files, signing, CI, secrets, or `apps/main_app/configs/*.json`.
- Generated files (`*.g.dart`, `*.config.dart`, `*.freezed.dart`) are not committed.
- Demo code lives only in `packages/dev/demo_mode`. Features keep a neutral seam
  (like `AuthConfig`) with empty defaults and never import `demo_mode`.

## Checklist

Feature:

- [ ] Package `packages/features/<feature>` with the layout in [feature-package.md](feature-package.md).
- [ ] `pubspec.yaml` declares only what the code imports; `flutter: generate: true`, `l10n.yaml`.
- [ ] Domain: entities, repository interface, use cases.
- [ ] Data: models, remote data source, repository implementation.
- [ ] Presentation: bloc (event/state), pages, widgets; the route provides the bloc.
- [ ] `<Feature>Module extends FeatureModule`, exported from `lib/<feature>.dart`.
- [ ] `di/injection.dart` with its own `init<Feature>Module`.
- [ ] `l10n/<feature>_en.arb` and `_id.arb`; generated Dart files committed like `auth`'s.
- [ ] Registered in `apps/main_app/pubspec.yaml` and `app_modules.dart`.

Demo:

- [ ] `demo_mode/lib/src/modules/<feature>/<feature>_mock_handlers.dart`.
- [ ] `<feature>_json_fixtures.dart` (Dart constants) and `fixtures/json/<feature>/*.json` (reference copies).
- [ ] Demo module registered in `demo_modules.dart` (the loader and routes derive from it).
- [ ] Error and empty scenarios covered.
- [ ] Handler tests; the fixtures-in-sync test passes.
- [ ] Autofill seam only if a form needs it (see [demo-mode.md](demo-mode.md)).

Quality:

- [ ] Tests for bloc, use case, repository, data source, and any redirect.
- [ ] `flutter analyze` clean for the new package and `main_app`; tests pass.
- [ ] No new package, no secret, no file outside scope; conventional commit and branch name.
