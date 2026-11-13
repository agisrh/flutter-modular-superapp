# Menu entries

Features that launch from the Home dashboard define their own `menuEntry` metadata on `<Feature>Module`. The Home package never imports feature packages; it reads compiled entries via `FeatureMenuRegistry` and intersects them with backend user permissions.

```dart
FeatureMenuEntry(
  id: 'orders',                                  // matched against backend permission code
  routePath: OrdersRoutes.containers,
  icon: SolarIcons.box,
  color: AppColors.brand.blue,
  titleBuilder: (context) => context.l10n.title,
  subtitleBuilder: (context) => context.l10n.subtitle,
  descriptionBuilder: (context) => context.l10n.description,
  order: 1,                                        // default order (backend permission.order overrides this)
  access: MenuAccess.permission,                   // MenuAccess.public or MenuAccess.permission (default)
)
```

## Access Policy (`MenuAccess`)

- `MenuAccess.public`: Visible to all authenticated users without requiring a backend permission check. The backend can still hide it by returning `enabled: false`.
- `MenuAccess.permission`: Visible only when the backend explicitly returns the module code with `enabled: true` (default policy).

| Policy | Backend does not mention | `enabled: true` | `enabled: false` |
|---|---|---|---|
| `public` | Visible | Visible | Hidden |
| `permission` | Hidden | Visible | Hidden |

> **Important Server-Side Security Note:**
> Hiding menu tiles in the mobile client is strictly a UX presentation convenience. True authorization and permission checks **must always be enforced on the server** for every API request. A hidden tile does not secure an endpoint.

In demo mode, features declare their mock permissions in their `DemoModule` companion via the `permissions` getter (see [demo-mode.md](demo-mode.md)).
