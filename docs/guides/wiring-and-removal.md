# Wiring a feature into the app and removing it

`feature:add` performs the wiring below inside the marker blocks of `app_modules.dart` and `apps/main_app/pubspec.yaml`; this is what it writes, for when you wire a module by hand.

1. `apps/main_app/pubspec.yaml`: add

   ```yaml
   orders:
     path: ../../packages/features/orders
   ```

2. `apps/main_app/lib/app_modules.dart`:

   ```dart
   List<FeatureModule> buildAppModules() => [
     AuthModule(),      // must stay first: it owns the login redirect
     HomeModule(),
     OrdersModule(),
   ];
   ```

   Order matters because the router asks each module's `redirect` top to bottom and the first
   non-null answer wins. Also, for `/` the router sends logged-in users to the last module's
   first route, so check `app_router.dart` before putting a new module last.

3. Run `dart run melos bootstrap` and `dart run melos run gen:all` (repo owner).

Delegates and routes are collected from `modules` automatically in `app.dart` and `app_router.dart`;
`injection.dart` calls each module's `registerDependencies`. No other file needs editing.

To remove a feature later, see [wiring-and-removal.md](wiring-and-removal.md) (`dart run melos run feature:remove -- <name>`).


## Removing a feature

To cleanly remove a feature and restore the repository to its prior state:

## Run `feature:remove`

```bash
# Preview what would be deleted and unregistered:
dart run melos run feature:remove -- <name> --dry-run

# Remove the feature:
dart run melos run feature:remove -- <name>
```

## What gets removed

- **Feature package:** `packages/features/<name>/` directory is completely deleted.
- **Demo module & fixtures:** `packages/dev/demo_mode/lib/src/modules/<name>/`, `packages/dev/demo_mode/fixtures/json/<name>/`, and test files under `packages/dev/demo_mode/test/modules/<name>_demo_module_test.dart` and `test/handlers/<name>_*` are deleted.
- **Registration points:** Automatically unwired from:
  - `apps/main_app/lib/app_modules.dart` (removes import and module entry from marker blocks).
  - `apps/main_app/pubspec.yaml` (removes dependency from marker block).
  - `packages/dev/demo_mode/lib/src/demo_modules.dart` (removes demo import and demo module entry from marker blocks).
  - `packages/dev/demo_mode/pubspec.yaml` (removes dependency if `--seed` was used).

## Safety protections & rejection

- **Core feature protection:** Core features (`auth` and `home`) cannot be removed without the `--force` flag.
- **Dependency check (pre-removal):** Before deleting any files, the CLI checks if any other package under `packages/` (aside from `main_app` and `demo_mode`, which are cleaned up automatically) declares a dependency on `<name>` in its `pubspec.yaml` or imports `package:<name>/`. If any dependent packages are found, removal is aborted and no files are touched.
- **Residual reference scan (post-removal):** After removing the package files and registration points, the CLI scans `apps/`, `packages/`, and `docs/` (excluding `docs/tasks/`):
  - Remaining mentions in `docs/` are reported as informational notices and do **not** fail the command.
  - Remaining code references in `apps/` or `packages/` (such as `package:<name>/`, `<Name>Module`, `<Name>DemoModule`) produce warnings and cause the command to exit with a non-zero code.

## Post-removal steps

Like `feature:add`, `feature:remove` does not run `bootstrap` or codegen automatically. After removing a feature, re-sync the monorepo:
```bash
dart run melos bootstrap
dart run melos run gen
dart run melos run lint
dart run melos run test
```
> Note: Bootstrapping will cleanly update `apps/main_app/pubspec.lock` to remove the unlinked feature dependency.
