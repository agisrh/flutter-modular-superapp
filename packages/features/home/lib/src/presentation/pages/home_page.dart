import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:home/src/l10n/home_l10n_extension.dart';
import 'package:home/src/presentation/bloc/home_menu/home_menu_bloc.dart';
import 'package:home/src/presentation/widgets/home_menu_content.dart';

/// The app's landing page: the features the user can open.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<HomeMenuBloc>(
      create: (_) => GetIt.I<HomeMenuBloc>()..add(const HomeMenuRequested()),
      child: Scaffold(
        backgroundColor: AppColors.surface.canvas,
        appBar: AppBar(
          title: Text(context.l10n.homeTitle),
          backgroundColor: AppColors.surface.white,
          surfaceTintColor: Colors.transparent,
        ),
        body: const SingleChildScrollView(
          padding: EdgeInsets.all(20),
          child: HomeMenuContent(),
        ),
      ),
    );
  }
}
