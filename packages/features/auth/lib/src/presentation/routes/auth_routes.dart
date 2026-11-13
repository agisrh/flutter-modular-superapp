import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:auth/src/l10n/auth_l10n_extension.dart';
import 'package:auth/src/presentation/bloc/login/login_bloc.dart';
import 'package:auth/src/presentation/pages/login_page.dart';
import 'package:auth/src/presentation/pages/auth_placeholder_page.dart';

class AuthRoutes {
  static const String login = '/login';
  static const String forgotPassword = '/forgot-password';

  /// Routes are where blocs are resolved from DI, so pages only read them
  /// from the widget tree.
  static List<GoRoute> get routes => [
        GoRoute(
          path: login,
          builder: (context, state) => BlocProvider(
            create: (_) => GetIt.I<LoginBloc>(),
            child: const LoginPage(),
          ),
        ),
        GoRoute(
          path: forgotPassword,
          builder: (context, state) =>
              AuthPlaceholderPage(title: context.l10n.forgotPasswordTitle),
        ),
      ];
}
