# API envelope and auth schemes

The app adapts backend response envelopes via `ApiEnvelope` from `core_api`.

## Presets
- **`StandardEnvelope` (default):** Standard Spring Boot envelope `{ success, code, message, data, errors, meta }`.
- **`RawEnvelope`:** Direct REST format where the HTTP body is directly the data payload; success is determined by HTTP status code (200-299), and error messages/codes are read from `message` and `code` keys if present.

To switch presets for a new project, configure it once in `apps/main_app/lib/di/injection.dart`:

```dart
// apps/main_app/lib/di/injection.dart
Future<void> configureDependencies(List<FeatureModule> modules) async {
  ApiEnvelopes.use(const StandardEnvelope()); // or const RawEnvelope()
  ...
}
```

When demo mode is active (`DEMO_MODE=true`), `DemoMode.install` automatically pairs the matching demo envelope builder (`StandardDemoEnvelope` or `RawDemoEnvelope`).

## Feature rules
- **Features must never parse envelopes directly.** Always use `ApiResponse.unwrapMap(response.data)`, `ApiResponse.unwrapItems(response.data)`, or `ApiResponse.unwrapPagination(response.data)`.
- Server errors are converted by `ErrorHandler.handle(e)`, which extracts machine-readable error codes (`failure.errorCode`) and human-readable messages via the active envelope adapter.

## Writing a custom adapter & demo builder
If your backend uses a custom envelope format:
1. Implement `ApiEnvelope` (`packages/core/core_api/lib/src/envelope/api_envelope.dart`):
   - `isSuccess(body, {statusCode})`
   - `data(body)`
   - `items(body)`
   - `pagination(body)`
   - `message(body)`
   - `errorCode(body)`
   - `fieldErrors(body)`
2. Implement a matching `DemoEnvelope` (`packages/dev/demo_mode/lib/src/core/demo_envelope.dart`):
   - `wrapOk(data, {message, code, meta, delay})`
   - `wrapError({statusCode, code, message, statusMessage, errors, meta, delay})`
3. Activate your adapter in `injection.dart` via `ApiEnvelopes.use(MyCustomEnvelope())` and configure `DemoMode.install`.
4. Demo fixtures under `fixtures/json/**` should only contain the **inner data payload**; `DemoEnvelope` adds the envelope wrapper at mock runtime.

# Auth schemes

The HTTP client in `core_api` attaches credentials and manages session lifecycle via `ApiAuth`.

## Default scheme
By default, requests use the standard Bearer token scheme:
- **Scheme:** `BearerScheme` (`Authorization: Bearer <accessToken>`).
- **Token Source:** `SessionTokenSource` (reads `accessToken` from `AppStorage`).
- **Refresh:** `TokenRefreshConfig` (posts to `AppEnv.api.refreshTokenEndpoint`, parses `accessToken` and `refreshToken` from response envelope).
- **Unauthorized Check:** HTTP status `401`.

## Custom headers and static tokens
Services that use non-Bearer schemes or static credentials configure `ApiAuth`:

```dart
// Custom header (e.g. X-Auth-Token without Bearer prefix)
final auth = ApiAuth(
  scheme: const HeaderScheme('X-Auth-Token'),
  tokens: SessionTokenSource(storage),
  refresh: TokenRefreshConfig(),
);

// Header with custom prefix (e.g. Authorization: Token <token>)
final tokenHeaderAuth = ApiAuth(
  scheme: const HeaderScheme('Authorization', prefix: 'Token'),
  tokens: SessionTokenSource(storage),
  refresh: TokenRefreshConfig(),
);

// Static token (convenience factory, no refresh config)
final staticAuth = ApiAuth.staticToken('fixed-token-value');
```

## Custom `isUnauthorized`
If a backend uses a status code other than 401, or an error code in the body of an error response, to denote an expired session (for example HTTP 403, or an error body with `{ "code": "SESSION_EXPIRED" }`), specify `isUnauthorized`. The predicate only sees error responses (non-2xx): a successful HTTP 200 response is never treated as an expired session, even if its body carries an error code.

```dart
final customAuth = ApiAuth(
  tokens: SessionTokenSource(storage),
  isUnauthorized: (error) {
    if (error.response?.statusCode == 403) return true;
    final data = error.response?.data;
    if (data is Map && data['code'] == 'SESSION_EXPIRED') return true;
    return false;
  },
  refresh: TokenRefreshConfig(),
);
```

## Refresh behavior: when logout happens vs when it does not
When a protected request receives an unauthorized response:
- **Logout and `SessionExpired`:** Only occurs when the refresh endpoint explicitly responds with **HTTP 400, 401, or 403** (meaning the refresh token itself is invalid or revoked), or when the refresh response returns an empty access token. In this case, `AppStorage.logout()` is called and `SessionExpired` is broadcast on `SessionEventBus`.
- **Transient failure (NO logout):** Timeouts (`connectionTimeout`, `receiveTimeout`), connection losses / offline errors, and HTTP 5xx responses from the refresh endpoint are treated as temporary issues. The user's session and existing tokens are **preserved** (no logout), and the original request fails with its original error so the UI can display a retry option.

## Security warnings
- **Static tokens compiled into the app are NOT secret:** Any string embedded in a mobile client binary can be extracted by decompilation or reverse engineering. Always inject static API keys via `--dart-define` from local uncommitted configuration files (`apps/main_app/configs/*.json`), never hardcode them in source code. True access authorization must always be enforced on the server.
- **Inspector header masking:** `tecta_inspector` automatically masks header keys containing `authorization`, `token`, `secret`, `pin`, or `cookie`. When choosing custom header names, include one of these keywords (e.g., `X-Auth-Token`) so sensitive values are not leaked into debug logs, and keep `logRequestHeader` disabled in production.
