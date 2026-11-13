import 'package:bloc_test/bloc_test.dart';
import 'package:core_api/core_api.dart';
import 'package:core_config/core_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home/src/domain/entities/home_menu_result.dart';
import 'package:home/src/domain/entities/resolved_feature_menu_entity.dart';
import 'package:home/src/domain/usecases/get_visible_home_menus_usecase.dart';
import 'package:home/src/presentation/bloc/home_menu/home_menu_bloc.dart';
import 'package:mocktail/mocktail.dart';

class MockGetVisibleHomeMenusUseCase extends Mock
    implements GetVisibleHomeMenusUseCase {}

FeatureMenuEntry _entry(String id) {
  return FeatureMenuEntry(
    id: id,
    routePath: '/$id',
    icon: 'box',
    color: const Color(0xFF2563EB),
    titleBuilder: (_) => id,
    subtitleBuilder: (_) => id,
    descriptionBuilder: (_) => id,
  );
}

void main() {
  setUpAll(() {
    registerFallbackValue(NoParams());
  });

  late MockGetVisibleHomeMenusUseCase useCase;

  setUp(() {
    useCase = MockGetVisibleHomeMenusUseCase();
  });

  group('HomeMenuBloc', () {
    test('initial state has initial status, empty menus, permissionsUnavailable false', () {
      final bloc = HomeMenuBloc(useCase);
      expect(bloc.state.status, HomeMenuStatus.initial);
      expect(bloc.state.menus, isEmpty);
      expect(bloc.state.permissionsUnavailable, isFalse);
    });

    blocTest<HomeMenuBloc, HomeMenuState>(
      'emits [loading, loaded] on success with permissionsUnavailable false',
      build: () {
        when(() => useCase(any())).thenAnswer(
          (_) async => Right(
            HomeMenuResult(
              menus: [
                ResolvedFeatureMenuEntity(entry: _entry('orders'), order: 1),
              ],
              permissionsUnavailable: false,
            ),
          ),
        );
        return HomeMenuBloc(useCase);
      },
      act: (bloc) => bloc.add(const HomeMenuRequested()),
      expect: () => [
        const HomeMenuState(
          status: HomeMenuStatus.loading,
          menus: [],
          permissionsUnavailable: false,
        ),
        HomeMenuState(
          status: HomeMenuStatus.loaded,
          menus: [
            ResolvedFeatureMenuEntity(entry: _entry('orders'), order: 1),
          ],
          permissionsUnavailable: false,
        ),
      ],
    );

    blocTest<HomeMenuBloc, HomeMenuState>(
      'emits [loading, failure] when use case returns Left(Failure)',
      build: () {
        when(() => useCase(any())).thenAnswer(
          (_) async => const Left(ServerFailure('Failed to load modules')),
        );
        return HomeMenuBloc(useCase);
      },
      act: (bloc) => bloc.add(const HomeMenuRequested()),
      expect: () => [
        const HomeMenuState(
          status: HomeMenuStatus.loading,
          menus: [],
          permissionsUnavailable: false,
        ),
        const HomeMenuState(
          status: HomeMenuStatus.failure,
          menus: [],
          errorMessage: 'Failed to load modules',
          permissionsUnavailable: false,
        ),
      ],
    );

    blocTest<HomeMenuBloc, HomeMenuState>(
      'emits [loading, loaded] with permissionsUnavailable true when API failed but public modules recovered',
      build: () {
        when(() => useCase(any())).thenAnswer(
          (_) async => Right(
            HomeMenuResult(
              menus: [
                ResolvedFeatureMenuEntity(
                  entry: _entry('public_app'),
                  order: 1,
                ),
              ],
              permissionsUnavailable: true,
            ),
          ),
        );
        return HomeMenuBloc(useCase);
      },
      act: (bloc) => bloc.add(const HomeMenuRequested()),
      expect: () => [
        const HomeMenuState(
          status: HomeMenuStatus.loading,
          menus: [],
          permissionsUnavailable: false,
        ),
        HomeMenuState(
          status: HomeMenuStatus.loaded,
          menus: [
            ResolvedFeatureMenuEntity(
              entry: _entry('public_app'),
              order: 1,
            ),
          ],
          permissionsUnavailable: true,
        ),
      ],
    );
  });
}
