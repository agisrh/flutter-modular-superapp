import 'package:auth/auth.dart';
import 'package:flutter/material.dart';
import 'package:core_api/core_api.dart';
import 'package:kalogkit/kalogkit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LoginForm extends StatelessWidget {
  const LoginForm({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Username Field
        Text(
          "Email",
          textAlign: TextAlign.center,
          style: KalogkitTypography.body2.copyWith(
            color: KalogkitColors.grey900,
          ),
        ),
        const SizedBox(height: 8),
        BlocBuilder<LoginBloc, LoginState>(
          buildWhen: (previous, current) => false,
          builder: (context, state) {
            return KalogkitTextField(
              placeholder: "Masukkan email Anda",
              initialValue: state.username,
              variant: KalogkitTextFieldVariant.filled,
              borderRadiusOverride: 10,
              prefixIcon: const Icon(SolarLinearIcons.letter, size: 20),
              onChanged: (val) => context.read<LoginBloc>().add(LoginUsernameChanged(val)),
            );
          },
        ),
        const SizedBox(height: 24),

        // Password Field
        BlocBuilder<LoginBloc, LoginState>(
          buildWhen: (previous, current) => false,
          builder: (context, state) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Kata Sandi",
                  textAlign: TextAlign.center,
                  style: KalogkitTypography.body2.copyWith(
                    color: KalogkitColors.grey900,
                  ),
                ),
                const SizedBox(height: 8),
                KalogkitTextField(
                  placeholder: "Masukkan kata sandi Anda",
                  initialValue: state.password,
                  obscureText: true,
                  borderRadiusOverride: 10,
                  variant: KalogkitTextFieldVariant.filled,
                  prefixIcon: const Icon(SolarLinearIcons.lock, size: 20),
                  onChanged: (val) => context.read<LoginBloc>().add(LoginPasswordChanged(val)),
                ),
              ],
            );
          },
        ),

        const SizedBox(height: 48),

        // Submit Button
        BlocBuilder<LoginBloc, LoginState>(
          builder: (context, state) {
            return KalogkitButton(
              label: "Masuk ke Akun",
              color: KalogkitButtonColor.secondary,
              borderRadius: const BorderRadius.all(Radius.circular(30)),
              height: 50,
              elevation: 0,
              loading: state.submissionStatus is SubmittingStatus,
              onPressed: state.isFormValid
                  ? () => context.read<LoginBloc>().add(const LoginSubmitted())
                  : null,
              fullWidth: true,
            );
          },
        ),
      ],
    );
  }
}
