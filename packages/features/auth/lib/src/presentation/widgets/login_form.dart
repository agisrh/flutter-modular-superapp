import 'package:auth/auth.dart';
import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:core_api/core_api.dart' hide State;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:auth/src/l10n/auth_l10n_extension.dart';

class LoginForm extends StatelessWidget {
  const LoginForm({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Username Field
        BlocBuilder<LoginBloc, LoginState>(
          buildWhen: (previous, current) =>
              false, // Only build once to prevent re-initialization of text
          builder: (context, state) {
            return AppTextField(
              label: l10n.loginUsernameLabel,
              placeholder: l10n.loginEmailHint,
              initialValue: state.username,
              prefixIcon: const Icon(LucideIcons.user, size: 20),
              onChanged: (val) => context.read<LoginBloc>().add(LoginUsernameChanged(val)),
            );
          },
        ),
        const SizedBox(height: 24),

        // Password Field
        BlocBuilder<LoginBloc, LoginState>(
          buildWhen: (previous, current) =>
              false, // Only build once to prevent re-initialization of text
          builder: (context, state) {
            return AppTextField(
              label: l10n.loginPasswordLabel,
              placeholder: l10n.loginPasswordHint,
              initialValue: state.password,
              isPassword: true,
              prefixIcon: const Icon(LucideIcons.lock, size: 20),
              onChanged: (val) => context.read<LoginBloc>().add(LoginPasswordChanged(val)),
            );
          },
        ),

        const SizedBox(height: 48),

        // Submit Button
        BlocBuilder<LoginBloc, LoginState>(
          builder: (context, state) {
            return AppButton(
              text: l10n.loginButton,
              isLoading: state.submissionStatus is SubmittingStatus,
              isEnabled: state.isFormValid,
              onPressed: () {
                context.read<LoginBloc>().add(const LoginSubmitted());
              },
            );
          },
        ),
      ],
    );
  }
}
