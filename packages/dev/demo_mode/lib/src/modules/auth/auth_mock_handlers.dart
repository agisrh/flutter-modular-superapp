import 'package:demo_mode/src/core/demo_envelope.dart';
import 'package:demo_mode/src/core/demo_json_loader.dart';
import 'package:demo_mode/src/core/demo_session_state.dart';
import 'package:demo_mode/src/core/mock_api_registry.dart';
import 'package:demo_mode/src/modules/auth/auth_form_seed.dart';

/// Mock endpoint handlers for the Auth module backed by `auth_json_fixtures.dart`.
class AuthMockHandlers {
  AuthMockHandlers(this._session, this._loader);

  final DemoSessionState _session;
  final DemoJsonLoader _loader;

  List<MockApiRoute> get routes => [
        MockApiRoute(
          method: 'POST',
          path: 'api/v1/auth/login',
          handler: _handleLogin,
        ),
        MockApiRoute(
          method: 'POST',
          path: 'api/v1/auth/refresh',
          handler: _handleRefresh,
        ),
        MockApiRoute(
          method: 'GET',
          path: 'api/v1/me',
          handler: _handleProfile,
        ),
      ];

  Future<MockApiResponse> _handleLogin(MockApiRequest request) async {
    final body = request.data is Map
        ? Map<String, dynamic>.from(request.data as Map)
        : const <String, dynamic>{};
    final username = (body['username'] as String? ?? '').trim();
    final password = body['password'] as String? ?? '';

    final fieldErrors = _missingFields(username, password);
    if (fieldErrors.isNotEmpty) return _incompleteLogin(fieldErrors);

    if (!AuthFormSeed.isKnownAccount(username) ||
        password != AuthFormSeed.password) {
      return _invalidCredentials();
    }
    return _loginSuccess(username);
  }

  List<Map<String, dynamic>> _missingFields(String username, String password) {
    return [
      if (username.isEmpty)
        {
          'field': 'username',
          'code': 'REQUIRED',
          'message': 'Username is required.',
        },
      if (password.isEmpty)
        {
          'field': 'password',
          'code': 'REQUIRED',
          'message': 'Password is required.',
        },
    ];
  }

  MockApiResponse _incompleteLogin(List<Map<String, dynamic>> fieldErrors) {
    return DemoEnvelope.error(
      statusCode: 400,
      code: 'VALIDATION_ERROR',
      message: 'Login data is incomplete.',
      errors: fieldErrors,
      meta: const {
        'requestId': 'demo-login-err-400',
        'path': '/api/v1/auth/login',
      },
    );
  }

  MockApiResponse _invalidCredentials() {
    return DemoEnvelope.error(
      statusCode: 401,
      code: 'INVALID_CREDENTIALS',
      message: 'Username or password is incorrect.',
      errors: const [
        {
          'field': 'password',
          'code': 'INVALID_VALUE',
          'message': 'Invalid credentials.',
        },
      ],
      meta: const {
        'requestId': 'demo-login-err-401',
        'path': '/api/v1/auth/login',
      },
    );
  }

  Future<MockApiResponse> _loginSuccess(String username) async {
    _session.activeUsername = username;

    final data = await _loader.load('auth/login_200.json');
    data['accessToken'] = _session.nextAccessToken();
    data['refreshToken'] = _session.nextRefreshToken();
    data['user'] = AuthFormSeed.profileFor(username);

    return DemoEnvelope.ok(
      data,
      message: 'Login successful.',
      meta: const {
        'requestId': 'demo-login-001',
      },
    );
  }

  Future<MockApiResponse> _handleRefresh(MockApiRequest request) async {
    final body = request.data is Map
        ? Map<String, dynamic>.from(request.data as Map)
        : const <String, dynamic>{};

    final refreshToken = (body['refreshToken'] as String? ?? '').trim();
    if (!refreshToken.startsWith('demo-refresh-')) {
      return DemoEnvelope.error(
        statusCode: 401,
        code: 'INVALID_REFRESH_TOKEN',
        message: 'The session has expired. Please log in again.',
        meta: const {
          'requestId': 'demo-refresh-err-401',
          'path': '/api/v1/auth/refresh',
        },
      );
    }

    final data = await _loader.load('auth/refresh_200.json');
    data['accessToken'] = _session.nextAccessToken();
    data['refreshToken'] = _session.nextRefreshToken();

    return DemoEnvelope.ok(
      data,
      message: 'Token refreshed.',
      meta: const {
        'requestId': 'demo-refresh-001',
      },
    );
  }

  Future<MockApiResponse> _handleProfile(MockApiRequest request) async {
    final data = await _loader.load('auth/me_200.json');
    data.addAll(AuthFormSeed.profileFor(_session.activeUsername));
    return DemoEnvelope.ok(
      data,
      message: 'Profile loaded.',
      meta: const {
        'requestId': 'demo-me-001',
      },
    );
  }
}
