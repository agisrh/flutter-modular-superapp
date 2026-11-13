# Demo mode

Demo mode answers API calls from in-app fixtures, so screens work offline with realistic data
and the empty/error states can be tried without a server. Everything demo-related lives in
`packages/dev/demo_mode`.

## How it works

`DEMO_MODE=true` (from `apps/main_app/configs/*.json`) makes `injection.dart` call
`DemoMode.install(serviceLocator)`, which attaches `MockApiInterceptor` to every API client through `ApiClientRegistry`.
The interceptor looks the request up in `MockApiRegistry` by `METHOD path`:

- Handler returns a response: it is used (after a short simulated latency).
- No handler registered, or the handler returns `null`: the request passes through to the real server.

So demo and real endpoints can be mixed endpoint by endpoint.

All demo code is behind the compile-time constant `AppEnv.features.isDemoMode`, and fixtures are
Dart constants (not Flutter assets), so release builds with `DEMO_MODE=false` carry no demo code or data.

## Folder layout

```text
packages/dev/demo_mode/
├── fixtures/json/orders/*.json                 # reference copies (handy for Swagger, kept in sync by a test)
├── lib/src/modules/orders/
│   ├── orders_json_fixtures.dart               # the real payloads as Dart consts
│   └── orders_mock_handlers.dart               # routes + scenario logic
└── test/handlers/                                 # add tests for the new routes
```

## Fixtures

Fixtures contain **only the inner `data` payload**. The outer envelope (`success`, `code`, `meta`, etc.) is wrapped dynamically by `DemoEnvelope` according to the active preset.

```dart
// orders_json_fixtures.dart
const Map<String, String> ordersJsonFixtures = <String, String>{
  'orders/containers_200.json': r'''
{
  "items": [
    { "id": "c-1", "number": "KLMU1234567" }
  ]
}
''',
  'orders/containers_200_empty.json': r'''
{
  "items": []
}
''',
};
```

Keep a byte-equivalent copy of each payload in `fixtures/json/orders/<name>.json`. A test fails if
the JSON files and the Dart constants drift apart or a file has no constant.

## Handlers

Handlers wrap responses using `DemoEnvelope.ok(data)` for success and `DemoEnvelope.error(...)` for errors:

```dart
class OrdersMockHandlers {
  OrdersMockHandlers(this._session, this._loader);
  final DemoSessionState _session;
  final DemoJsonLoader _loader;

  List<MockApiRoute> get routes => [
        MockApiRoute(
          method: 'GET',
          path: 'api/v1/orders/containers',
          handler: _handleContainers,
        ),
      ];

  Future<MockApiResponse> _handleContainers(MockApiRequest request) async {
    // Empty state scenario
    if (request.queryParameters['scenario'] == 'empty') {
      final data = await _loader.load('orders/containers_200_empty.json');
      return DemoEnvelope.ok(data);
    }

    // Error state scenario
    if (request.queryParameters['scenario'] == 'error') {
      return DemoEnvelope.error(
        statusCode: 500,
        code: 'SERVICE_UNAVAILABLE',
        message: 'The container service is currently unavailable.',
      );
    }

    final data = await _loader.load('orders/containers_200.json');
    return DemoEnvelope.ok(data, message: 'Containers loaded.');
  }
}
```

- Handlers use `DemoEnvelope.ok(data)` to wrap fixture data into the active envelope.
- Errors use `DemoEnvelope.error(statusCode:, code:, message:, errors:)`; no fixture file needed for generic error envelopes.
- `loader.load` returns a deep copy, so mutating `data` per request is safe.
- Validate request bodies in the handler when the real API would (see `AuthMockHandlers._handleLogin`).
- `DemoSessionState` holds per-session state (for example the active user); extend it if the new
  feature needs shared state.
- Paths are normalized (no leading/trailing slash, no query string); query parameters are in `request.queryParameters`.
- Optional per-response `delay:` overrides the default 300 ms latency.

## Register the feature in demo_mode

`feature:add` writes the demo module and its registration for you; this is what it produces, for when you add a demo module by hand.

1. Create a `DemoModule` subclass in `lib/src/modules/orders/orders_demo_module.dart`:

   ```dart
   class OrdersDemoModule extends DemoModule {
     const OrdersDemoModule();

     @override
     String get name => 'orders';

     @override
     Map<String, String> get fixtures => ordersJsonFixtures;

     @override
     List<DemoModulePermission> get permissions => const [
           DemoModulePermission(code: 'orders', enabled: true, order: 1),
         ];

     @override
     List<MockApiRoute> routes(DemoSessionState session, DemoJsonLoader loader) =>
         OrdersMockHandlers(session, loader).routes;

     @override
     void seed(GetIt getIt) {
       // Optional: seed autofill / demo config if needed (see the autofill section)
     }
   }
   ```

2. Register the module with one entry in `lib/src/demo_modules.dart`:

   ```dart
   // feature-registry:demo-imports begin
   import 'package:demo_mode/src/modules/auth/auth_demo_module.dart';
   import 'package:demo_mode/src/modules/orders/orders_demo_module.dart';
   // feature-registry:demo-imports end

   final List<DemoModule> demoModules = <DemoModule>[
     // feature-registry:demo-modules begin
     AuthDemoModule(),
     OrdersDemoModule(),
     // feature-registry:demo-modules end
   ];
   ```

3. Export from `lib/demo_mode.dart` only what other packages need (usually nothing).

`main_app/di/injection.dart` does not change.

## Autofill for demo (only if a form needs it)

Pattern used by login (`AuthConfig`), keeping features free of `demo_mode`:

1. In the feature, add a tiny config holder with empty defaults and register it in `init<Feature>Module`:

   ```dart
   class OrdersConfig { String demoContainerNumber = ''; }
   // in initOrdersModule: register OrdersConfig as a lazy singleton if missing
   ```

2. The bloc takes it through a `@factoryMethod` and uses it only for the initial state:

   ```dart
   @factoryMethod
   factory SearchBloc.withConfig(SearchUseCase u, OrdersConfig c) => SearchBloc(u, c);
   ```

3. In `demo_mode`, fill it inside the module's `seed(GetIt getIt)` method in `orders_demo_module.dart` (called automatically by `DemoMode.install`), reading values from a
   seed class like `AuthFormSeed`. `demo_mode` may then depend on the feature package.

If a second screen in the same feature needs a demo value, reuse the same holder instead of creating a
new one; add a field only when the value is new.
