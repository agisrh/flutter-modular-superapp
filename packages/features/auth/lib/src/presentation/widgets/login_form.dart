import 'package:auth/src/l10n/auth_l10n_extension.dart';
import 'package:auth/src/presentation/bloc/login/login_bloc.dart';
import 'package:auth/src/presentation/routes/auth_routes.dart';
import 'package:auth/src/presentation/widgets/login_fields.dart';
import 'package:core_api/core_api.dart';
import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class LoginForm extends StatelessWidget {
  const LoginForm({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final labelStyle = textTheme.labelLarge?.copyWith(
      color: AppColors.ink.c700,
      fontWeight: FontWeight.w600,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BlocBuilder<LoginBloc, LoginState>(
          buildWhen: (previous, current) => false,
          builder: (context, state) => Text(
            context.l10n.identifierLabel(state.identifierType),
            style: labelStyle,
          ),
        ),
        const SizedBox(height: 8),
        const LoginIdentifierField(),
        const SizedBox(height: 20),
        Text(context.l10n.loginPasswordLabel, style: labelStyle),
        const SizedBox(height: 8),
        const LoginPasswordField(),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: _ForgotPasswordButton(textTheme: textTheme),
        ),
        const SizedBox(height: 16),
        const _SubmitButton(),
      ],
    );
  }
}

class _ForgotPasswordButton extends StatelessWidget {
  const _ForgotPasswordButton({required this.textTheme});

  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () => context.push(AuthRoutes.forgotPassword),
      style: TextButton.styleFrom(
        foregroundColor: AppColors.brand.blue,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        minimumSize: const Size(0, 36),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(
        context.l10n.loginForgotPassword,
        style: textTheme.labelMedium?.copyWith(
          color: AppColors.brand.blue,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _SubmitButton extends StatelessWidget {
  const _SubmitButton();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LoginBloc, LoginState>(
      builder: (context, state) {
        return AppButton(
          label: context.l10n.loginButton,
          borderRadius: const BorderRadius.all(Radius.circular(12)),
          height: 52,
          elevation: 0,
          loading: state.submissionStatus is SubmittingStatus,
          onPressed: state.isFormValid
              ? () => context.read<LoginBloc>().add(const LoginSubmitted())
              : null,
          fullWidth: true,
        );
      },
    );
  }
}
