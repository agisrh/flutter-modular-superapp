part of 'home_menu_bloc.dart';

abstract class HomeMenuEvent extends Equatable {
  const HomeMenuEvent();

  @override
  List<Object?> get props => [];
}

/// Dispatched when the Home dashboard requests the user's visible module menus.
class HomeMenuRequested extends HomeMenuEvent {
  const HomeMenuRequested();
}
