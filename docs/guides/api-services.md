# API services per feature

By default, features communicate through the primary `CoreApiService` against the global `BASE_URL`. When a feature communicates with a dedicated backend subsystem (for example, a standalone Reports backend or external partner API), it declares its own API service in its `FeatureModule`.

## When to use a dedicated API service
- The feature communicates with a distinct host or port from the main API.
- The feature requires different authentication headers or credentials (e.g. static partner token, custom header name, or unauthenticated public endpoints).
- Removing the feature package should also remove all references to that service's URLs without leaving leftover configuration in `configs/*.json`.

## URL determination precedence
The effective base URL for a declared service is resolved in the following priority:
1. **`--dart-define` override:** Service-specific override (`spec.baseUrlOverride`), when non-empty.
2. **Per-flavor URL:** Configured in `spec.baseUrls[flavor]`.
3. **Global `BASE_URL`:** Fallback to `AppEnv.api.baseUrl()`.

## Declaring a service in `FeatureModule`
Specify the service in `apiServices` inside your module definition:

```dart
// packages/features/reports/lib/src/reports_module.dart
class ReportsModule extends FeatureModule {
  @override
  List<ApiServiceSpec> get apiServices => const [
        ApiServiceSpec(
          name: 'reports', // Lowercase, used as DI instanceName
          baseUrls: {
            Flavor.development: 'https://reports-dev.example.test/',
            Flavor.production: 'https://reports.example.test/',
          },
          baseUrlOverride: String.fromEnvironment('REPORTS_BASE_URL'),
          auth: ApiAuthSpec.session(
            headerName: 'X-Reports-Token',
            prefix: 'Bearer',
          ),
        ),
      ];
  // ...
}
```

In your data source or repository, inject the named `CoreApiService`:
```dart
@injectable
class ReportsRemoteDataSource {
  ReportsRemoteDataSource(@Named('reports') this._client);
  final CoreApiService _client;
  // ...
}
```

## Three types of authentication
Declared services support three auth specifications via `ApiAuthSpec`.

> **Required `auth` policy:** `auth` is a **required parameter** on `ApiServiceSpec` without any default value. Services with their own host must explicitly declare their authentication mechanism (`session`, `staticToken`, or `none`) so shared user session tokens are never accidentally sent to third-party or isolated services.

- **`ApiAuthSpec.session({headerName, prefix})`:** Uses the user's shared session token from `AppStorage`. If unspecified, defaults to `Authorization: Bearer <token>`.
- **`ApiAuthSpec.staticToken({required token, headerName, prefix})`:** Injects a fixed token string (e.g. from `String.fromEnvironment('REPORTS_API_KEY')`). Has no refresh flow and does not alter session storage on failure. In release builds requiring a backend (`AppEnv.validate`), declaring a `staticToken` with an empty string is rejected during configuration validation.
- **`ApiAuthSpec.none()`:** Public endpoints. Never attaches any authorization headers or tokens.

## Refresh behavior: always targets host auth
When a service configured with `ApiAuthSpec.session` receives an unauthorized (401) response:
- The silent token refresh request is sent to the **host auth** (the main app's configured auth endpoint `AppEnv.api.baseUrl()`), **not** the service's own host.
- Once the refresh succeeds and new tokens are persisted to `AppStorage`, the original request is retried against the service's host with the refreshed token attached.

## Security warning for static tokens
Static tokens compiled into the application binary are **not secrets**. Anyone can decompile the APK/IPA and extract the string. Always:
- Inject static API keys via `--dart-define` sourced from local uncommitted configuration files (`apps/main_app/configs/*.json`), never hardcode them in version-controlled Dart code.
- Enforce access permissions, authorization, and data isolation on the backend server.

## Demo mode mock routing limitation
`DemoMode.install` automatically attaches `MockApiInterceptor` across all clients registered in `ApiClientRegistry`.
Because `MockApiRegistry` matches mock routes using relative paths (e.g. `api/v1/vehicles`), two distinct services declaring the exact same relative path will collide on mock routing. When defining demo routes for multi-service modules, ensure relative paths are namespace-prefixed (e.g. `api/v1/reports/...` vs `api/v1/orders/...`).
