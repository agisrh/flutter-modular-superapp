import 'package:core_config/core_config.dart';
import 'package:core_storage/core_storage.dart';

import 'api_auth.dart';
import 'auth_scheme.dart';
import 'token_refresh_config.dart';
import 'token_source.dart';

/// Maps an [ApiAuthSpec] declared in `core_config` into a concrete [ApiAuth]
/// configured for runtime network operations.
///
/// Returns `null` when [spec] is [ApiAuthSpec.none].
ApiAuth? apiAuthFromSpec(ApiAuthSpec spec, AppStorage storage) {
  switch (spec.type) {
    case ApiAuthType.session:
      final AuthScheme scheme;
      if (spec.headerName != null && spec.headerName!.isNotEmpty) {
        scheme = HeaderScheme(spec.headerName!, prefix: spec.prefix ?? '');
      } else if (spec.prefix != null && spec.prefix!.isNotEmpty) {
        scheme = HeaderScheme('Authorization', prefix: spec.prefix!);
      } else {
        scheme = const BearerScheme();
      }
      return ApiAuth(
        scheme: scheme,
        tokens: SessionTokenSource(storage),
        refresh: TokenRefreshConfig(),
        isUnauthorized: defaultIsUnauthorized,
      );

    case ApiAuthType.staticToken:
      final AuthScheme scheme;
      if (spec.headerName != null && spec.headerName!.isNotEmpty) {
        scheme = HeaderScheme(spec.headerName!, prefix: spec.prefix ?? '');
      } else if (spec.prefix != null && spec.prefix!.isNotEmpty) {
        scheme = HeaderScheme('Authorization', prefix: spec.prefix!);
      } else {
        scheme = const HeaderScheme('Authorization', prefix: 'Bearer');
      }
      return ApiAuth(
        scheme: scheme,
        tokens: StaticTokenSource(spec.token ?? ''),
        refresh: null,
        isUnauthorized: defaultIsUnauthorized,
      );

    case ApiAuthType.none:
      return null;
  }
}
