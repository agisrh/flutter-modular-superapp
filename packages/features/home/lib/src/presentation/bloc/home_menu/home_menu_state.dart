part of 'home_menu_bloc.dart';

enum HomeMenuStatus { initial, loading, loaded, failure }

class HomeMenuState extends Equatable {
  const HomeMenuState({
    required this.status,
    required this.menus,
    this.errorMessage,
    this.permissionsUnavailable = false,
  });

  factory HomeMenuState.initial() => const HomeMenuState(
        status: HomeMenuStatus.initial,
        menus: [],
        permissionsUnavailable: false,
      );

  final HomeMenuStatus status;
  final List<ResolvedFeatureMenuEntity> menus;
  final String? errorMessage;
  final bool permissionsUnavailable;

  HomeMenuState copyWith({
    HomeMenuStatus? status,
    List<ResolvedFeatureMenuEntity>? menus,
    String? errorMessage,
    bool? permissionsUnavailable,
  }) {
    return HomeMenuState(
      status: status ?? this.status,
      menus: menus ?? this.menus,
      errorMessage: errorMessage ?? this.errorMessage,
      permissionsUnavailable:
          permissionsUnavailable ?? this.permissionsUnavailable,
    );
  }

  @override
  List<Object?> get props => [
        status,
        menus,
        errorMessage,
        permissionsUnavailable,
      ];
}
