import 'package:equatable/equatable.dart';

sealed class QuizSolveEvent extends Equatable {
  const QuizSolveEvent();

  @override
  List<Object?> get props => [];
}

class QuizSolveStarted extends QuizSolveEvent {
  const QuizSolveStarted({required this.targetId, required this.targetDisplayName, this.isRetry = false});

  final String targetId;
  final String targetDisplayName;

  /// True when this (re-)dispatch is the failed-result "Retry" action
  /// re-solving in place, rather than the initial load — see
  /// `QuizSolveState.retryUsed`.
  final bool isRetry;

  @override
  List<Object?> get props => [targetId, targetDisplayName, isRetry];
}

class QuizSolveOptionSelected extends QuizSolveEvent {
  const QuizSolveOptionSelected(this.displayIndex);

  final int displayIndex;

  @override
  List<Object?> get props => [displayIndex];
}

/// Advances to the next question, or submits if the current question is the
/// last one.
class QuizSolveNextRequested extends QuizSolveEvent {
  const QuizSolveNextRequested();
}
