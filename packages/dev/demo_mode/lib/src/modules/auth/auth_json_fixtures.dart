/// Compile-time dummy JSON payloads for the `auth` demo module.
/// Kept in sync with `fixtures/json/auth/*.json` (unbundled from Flutter assets).
const Map<String, String> authJsonFixtures = <String, String>{
  'auth/login_200.json': r'''
{
  "tokenType": "Bearer",
  "accessToken": "demo-access-demo-1",
  "refreshToken": "demo-refresh-demo-1",
  "expiresIn": 3600,
  "user": {
    "id": "usr-demo",
    "username": "demo",
    "fullName": "Budi Santoso",
    "email": "budi.santoso@example.test",
    "role": "USER",
    "branchCode": "MAIN",
    "branchName": "Main Branch",
    "avatarUrl": null
  }
}
''',
  'auth/login_400_validation.json': r'''
{}
''',
  'auth/login_401_unauthorized.json': r'''
{}
''',
  'auth/me_200.json': r'''
{
  "id": "usr-demo",
  "username": "demo",
  "fullName": "Budi Santoso",
  "email": "budi.santoso@example.test",
  "role": "USER",
  "branchCode": "MAIN",
  "branchName": "Main Branch",
  "avatarUrl": null
}
''',
  'auth/refresh_200.json': r'''
{
  "tokenType": "Bearer",
  "accessToken": "demo-access-demo-2",
  "refreshToken": "demo-refresh-demo-2",
  "expiresIn": 3600
}
''',
  'auth/refresh_401_unauthorized.json': r'''
{}
''',
};
