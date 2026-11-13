# Pitfalls

- **Form not prefilled in demo.** The generated `injection.config.dart` is stale. Run
  `dart run melos run gen`, then do a full restart (not hot reload).
- **A new route or delegate is missing.** The module is not in `app_modules.dart` or `main_app/pubspec.yaml`.
- **Redirect order surprises.** `AuthModule` must stay first; a new module that returns a redirect
  can shadow others depending on its position.
- **"Missing Dart fixture entry" test failure.** A JSON file under `fixtures/json` has no matching entry
  in `<feature>_json_fixtures.dart`, or the content differs.
- **Mock never answers.** The route path has a typo or is not returned by the demo module's `routes`;
  paths are matched as `METHOD normalized/path` and the method must be upper case.
- **Feature imports another feature or `demo_mode`.** Move the shared piece to `core_*`
  (for example `AppRoutes` in `core_config`) or add a neutral seam.
- **Strings hardcoded in code.** Put them in the `.arb` files; failures should expose an `errorCode`
  that the UI maps to a localized message.
- **Tokens or secrets in logs or fixtures.** Use obviously fake values; the inspector masks common keys.
- **Home menu tile missing.** Ensure the module exposes `menuEntry` returning a `FeatureMenuEntry`. If the entry uses `MenuAccess.permission` (default), verify that the backend returns that module code with `enabled: true` (or in demo mode, declare it in `DemoModule.permissions`). If it uses `MenuAccess.public`, it appears automatically unless explicitly disabled by backend.
