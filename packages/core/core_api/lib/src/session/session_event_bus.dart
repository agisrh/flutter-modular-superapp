import 'dart:async';

/// Events that can be emitted by the session event bus.
sealed class SessionEvent {}

/// Emitted when the user's session has expired (401 from a non-auth endpoint).
class SessionExpired extends SessionEvent {}

/// Emitted when the user explicitly logs out.
class SessionLoggedOut extends SessionEvent {}

/// A singleton event bus for broadcasting session-related events.
///
/// Use [SessionEventBus.instance] to access the singleton.
/// [CoreAuthInterceptor] emits events when a 401 is received.
/// The root widget (or AppBloc) should listen and react accordingly.
class SessionEventBus {
  SessionEventBus._();
  static final SessionEventBus instance = SessionEventBus._();

  final _controller = StreamController<SessionEvent>.broadcast();

  /// Stream of session events to listen to.
  Stream<SessionEvent> get stream => _controller.stream;

  /// Emits a [SessionEvent] to all listeners.
  void emit(SessionEvent event) {
    if (!_controller.isClosed) {
      _controller.add(event);
    }
  }

  /// Closes the stream. Call only when the app is shutting down.
  void dispose() => _controller.close();
}
