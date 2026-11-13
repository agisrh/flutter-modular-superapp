# Testing, verification and release

## Tests

Use `mocktail` and `bloc_test` (re-exported through `shared_test`). Mocks live in `test/helpers/<feature>_mocks.dart`
(see `auth_mocks.dart`); `shared_test` also provides `MockAppStorage` and `MockCoreApiService`.

| Layer | What to cover |
| --- | --- |
| Model | `fromJson` for the envelope and unwrapped shapes, missing fields |
| Remote data source | correct path/method/body; envelope unwrapped |
| Repository | success; server/network exception mapped to the right `Failure`; storage writes only on success |
| Use case | forwards params and returns the repository result (both `Right` and `Left`) |
| Bloc | initial state; each event; success and failure; invalid input does nothing |
| Module redirect (if any) | each rule, using `AuthModule(getIt: GetIt.asNewInstance())` style isolation |
| Demo handlers | each route: success, validation/401/500 scenarios; `DemoMockRoutes.all()` includes the new routes |

Never delete, skip (`skip`, `xit`, `.only`) or loosen an existing test to make a change pass.

## Verify (repo owner)

Agents do not run these; the repo owner does:

```bash
fvm install
dart run melos bootstrap
dart run melos run gen:all        # l10n + DI config
dart run melos run lint
dart run melos run test
```

`dart run melos run setup` does the first three steps for a fresh clone and ends with `dart run melos run doctor`,
which checks the toolchain (fvm, flutterfire on macOS, CocoaPods), that every package with injectable classes has an
up-to-date `injection.config.dart`, and the git-ignored local files (firebase options, `configs/<flavor>.json`). Run
`doctor` whenever the app fails to build after switching branches: a stale generated config is the usual cause, and the
fix it prints is `gen:all` (delete `.dart_tool/build` in the package first if `build_runner` crashes).

Release builds validate the build configuration at startup (`AppEnv.validate()`): `BASE_URL` must be an absolute https
URL, and `FLAVOR` and `LOCAL_STORAGE` must be set, otherwise the app stops with a message listing every problem instead
of silently talking to the development host. Debug builds keep the development defaults, and demo builds
(`DEMO_MODE=true`) do not need a `BASE_URL`.

Then run the app with `DEMO_MODE=true` (do a full restart after codegen) and check: the screen loads
fixtures, empty and error scenarios render correctly, forms are prefilled, navigation and redirects behave.
Also run once with `DEMO_MODE=false` to confirm nothing depends on demo data.

## Commit and PR

- Branch: `<type>/<short-description>`, for example `feat/orders-container-list`; never on `main`.
- One logical change per commit, Conventional Commits, English, imperative, max 72 chars:
  `feat(orders): add container list screen`, `feat(demo): add orders mock routes`.
  Keep demo changes in a separate commit from the feature when practical.
- Do not commit generated files (`*.config.dart`, `*.g.dart`), `.env`, secrets, or unrelated files.
- Open a draft PR (`gh pr create --draft`) against `main`. Do not tick checklist items that were not done
  (device testing, builds).
- Call out any public API change to shared packages (`core_*`) in the PR description.


## Cutting over to the real backend

Do it endpoint by endpoint:

1. Once an endpoint is live, remove its route from `<feature>_mock_handlers.dart` (or return `null`
   from the handler). Requests then fall through to the server.
2. Keep fixtures only for scenarios still needed for demos or tests.
3. When no mock is needed anymore, set `"DEMO_MODE": false` and the real `BASE_URL` in the config files
   (repo owner). Then the demo code is compiled out of the build.
