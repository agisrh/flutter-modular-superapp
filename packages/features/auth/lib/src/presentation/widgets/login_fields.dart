import 'package:auth/src/l10n/auth_l10n_extension.dart';
import 'package:auth/src/presentation/bloc/login/login_bloc.dart';
import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Leading icon used inside the filled login text fields.
class _FieldIcon extends StatelessWidget {
  const _FieldIcon(this.icon);

  final String icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 5, 12),
      child: SolarIcon(
        icon,
        size: 20,
        color: AppColors.ink.c500,
        style: SolarIconStyle.boldDuotone,
      ),
    );
  }
}

/// Identifier (username or email) input of the login form.
class LoginIdentifierField extends StatelessWidget {
  const LoginIdentifierField({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LoginBloc, LoginState>(
      buildWhen: (previous, current) => false,
      builder: (context, state) {
        return SizedBox(
          height: 52,
          child: AppTextField(
            placeholder: context.l10n.identifierHint(state.identifierType),
            initialValue: state.identifier,
            keyboardType: state.identifierType.keyboardType,
            variant: AppTextFieldVariant.filled,
            borderRadius: 10,
            prefixIcon: const _FieldIcon(SolarIcons.user),
            onChanged: (val) =>
                context.read<LoginBloc>().add(LoginIdentifierChanged(val)),
          ),
        );
      },
    );
  }
}

/// Password input with a visibility toggle.
class LoginPasswordField extends StatelessWidget {
  const LoginPasswordField({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LoginBloc, LoginState>(
      buildWhen: (previous, current) =>
          previous.obscurePassword != current.obscurePassword,
      builder: (context, state) {
        return SizedBox(
          height: 52,
          child: AppTextField(
            placeholder: context.l10n.loginPasswordHint,
            initialValue: state.password,
            obscureText: state.obscurePassword,
            variant: AppTextFieldVariant.filled,
            borderRadius: 10,
            prefixIcon: const _FieldIcon(SolarIcons.lockPassword),
            suffixIcon: IconButton(
              onPressed: () => context
                  .read<LoginBloc>()
                  .add(const LoginPasswordVisibilityToggled()),
              splashRadius: 20,
              icon: SolarIcon(
                state.obscurePassword ? SolarIcons.eyeClosed : SolarIcons.eye,
                size: 20,
                color: AppColors.ink.c500,
                style: SolarIconStyle.boldDuotone,
              ),
            ),
            onChanged: (val) =>
                context.read<LoginBloc>().add(LoginPasswordChanged(val)),
          ),
        );
      },
    );
  }
}
