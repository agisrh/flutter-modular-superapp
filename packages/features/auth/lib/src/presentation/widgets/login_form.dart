import 'package:auth/auth.dart';
import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:core_api/core_api.dart' hide State;
import 'package:lucide_icons_flutter/lucide_icons.dart';

class LoginForm extends StatelessWidget {
  const LoginForm({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Username Field
        BlocBuilder<LoginBloc, LoginState>(
          buildWhen: (previous, current) =>
              false, // Only build once to prevent re-initialization of text
          builder: (context, state) {
            return AppTextField(
              label: 'Username',
              placeholder: 'Enter your username',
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
              label: 'Password',
              placeholder: 'Enter your password',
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
              text: 'Login',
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
