# UI kit

All UI components in features are provided by `core_ui` using the `App*` prefix:
- `AppButton`: `label`, `onPressed`, `variant` (`contained`, `outlined`, `text`), `size` (`small`, `medium`), `loading`, `icon`, `fullWidth`, `height`, `borderRadius`.
- `AppTextField`: `placeholder`, `initialValue`, `controller`, `obscureText`, `onChanged`, `prefixIcon`, `suffixIcon`, `keyboardType`, `textInputAction`, `errorText`, `enabled`, `variant` (`filled`, `outlined`), `borderRadius`.
- `AppSnackbar.show(context, message:, variant:)`: semantic notifications (`info`, `success`, `warning`, `error`).
- `AppEmptyState`: empty, error, offline, search, and permission state presentation with illustrations and CTA.
- `AppTheme.build({brightness, primaryColor, secondaryColor})`: base theme configuration for the app shell.

## Golden rules
- **Features only use `App*` components from `core_ui`.** Never import `tecta_ui` or use `Tc*` widgets in features.
- Never add `tecta_ui` to a feature package's `pubspec.yaml`.

## How the two kits work
The design system supports two underlying implementations selected at build/installation time (not runtime flags):
- **`tecta` (default):** wraps `tecta_ui` widgets under `packages/core/core_ui/lib/src/kit/tecta/`.
- **`material`:** pure Flutter Material 3 widgets under `packages/core/core_ui/lib/src/kit/material/`.

The active kit is selected by a single export line in `packages/core/core_ui/lib/src/kit/kit.dart`:

```dart
export 'tecta/kit_tecta.dart'; // or 'material/kit_material.dart'
```

Switching kits during setup/wizard changes only that one line. Both kits implement the exact same public API contract, so all feature code remains 100% identical.
