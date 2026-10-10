import 'dart:async';

import 'package:equatable/equatable.dart';

sealed class QuizSolveEvent extends Equatable {
  const QuizSolveEvent();

  @override
  List<Object?> get props => [];
}

class QuizSolveStarted extends QuizSolveEvent {
  const QuizSolveStarted({
    required this.targetId,
    required this.targetDisplayName,
    this.isRetry = false,
  });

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

/// Records leaving an in-progress quiz as a failed attempt before allowing
/// the route to close. The completion value lets the page stay open if the
/// server could not persist the attempt.
class QuizSolveAbandonRequested extends QuizSolveEvent {
  const QuizSolveAbandonRequested({required this.completion});

  final Completer<bool> completion;

  @override
  List<Object?> get props => [completion];
}
