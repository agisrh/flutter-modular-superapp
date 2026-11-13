import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tecta_inspector/tecta_inspector.dart';

class TcBlocObserver extends BlocObserver {
  @override
  void onTransition(Bloc bloc, Transition transition) {
    super.onTransition(bloc, transition);
    if (!TcInspector.enabled) return;

    TcInspector.log(
      'BLoC Transition: ${bloc.runtimeType}',
      metadata: {
        'event': '${transition.event}',
        'currentState': '${transition.currentState}',
        'nextState': '${transition.nextState}',
      },
    );
  }

  @override
  void onError(BlocBase bloc, Object error, StackTrace stackTrace) {
    super.onError(bloc, error, stackTrace);
    if (!TcInspector.enabled) return;

    TcInspector.logError(
      'BLoC Error: ${bloc.runtimeType}',
      error: error,
      stackTrace: stackTrace,
    );
  }
}
