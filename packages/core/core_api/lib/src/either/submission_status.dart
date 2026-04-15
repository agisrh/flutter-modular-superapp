import 'package:equatable/equatable.dart';

/// [SubmissionStatus] is a sealed class representing the lifecycle of any
/// form submission or asynchronous operation.
sealed class SubmissionStatus extends Equatable {
  const SubmissionStatus();

  @override
  List<Object?> get props => [];
}

/// The initial state of the submission before any action has been taken.
class InitialStatus extends SubmissionStatus {
  const InitialStatus();
}

/// Indicates that the submission is currently in progress.
class SubmittingStatus extends SubmissionStatus {
  const SubmittingStatus();
}

/// Indicates that the submission was successful and optionally carries [data].
class SubmissionSuccess<T> extends SubmissionStatus {
  final T? data;

  const SubmissionSuccess([this.data]);

  @override
  List<Object?> get props => [data];
}

/// Indicates that the submission failed with a specific [message].
class SubmissionFailure extends SubmissionStatus {
  final String message;

  const SubmissionFailure(this.message);

  @override
  List<Object?> get props => [message];
}
