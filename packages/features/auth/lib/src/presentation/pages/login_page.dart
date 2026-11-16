import 'package:flutter/material.dart';
import 'package:core_api/core_api.dart';
import 'package:core_config/core_config.dart';
import 'package:core_ui/core_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:auth/src/domain/auth_error_codes.dart';
import 'package:auth/src/l10n/auth_l10n_extension.dart';
import 'package:auth/src/presentation/bloc/login/login_bloc.dart';
import 'package:auth/src/presentation/widgets/login_footer.dart';
import 'package:auth/src/presentation/widgets/login_form.dart';
import 'package:auth/src/presentation/widgets/login_header.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface.canvas,
      body: const _LoginContent(),
    );
  }
}

class _LoginContent extends StatelessWidget {
  const _LoginContent();

  @override
  Widget build(BuildContext context) {
    return BlocListener<LoginBloc, LoginState>(
      listenWhen: (previous, current) =>
          previous.submissionStatus != current.submissionStatus,
      listener: (context, state) {
        final status = state.submissionStatus;
        if (status is SubmissionFailure) {
          AppSnackbar.show(
            context,
            duration: const Duration(seconds: 5),
            variant: AppSnackbarVariant.error,
            message: status is LoginSubmissionFailure &&
                    status.errorCode == AuthErrorCodes.emptyAccessToken
                ? context.l10n.loginErrorNoToken
                : status.message,
          );
          context.read<LoginBloc>().add(const LoginStatusReset());
        } else if (status is SubmissionSuccess) {
          context.go(AppRoutes.home);
        }
      },
      child: SafeArea(
        child: Align(
          alignment: const Alignment(0, -0.35),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const LoginHeader(),
                  const SizedBox(height: 28),
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.surface.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.line.soft,
                        width: 1,
                      ),
                    ),
                    child: const LoginForm(),
                  ),
                  const SizedBox(height: 24),
                  const LoginFooter(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
