import 'package:equatable/equatable.dart';

sealed class QuizAttemptsEvent extends Equatable {
  const QuizAttemptsEvent();

  @override
  List<Object?> get props => [];
}

/// Dispatched the first time the "Attempts" tab is opened — fetched
/// lazily, not alongside `MyQuizzesStarted`, since most visits to My
/// Quizzes never open it. A no-op if already loaded/loading (see
/// `QuizAttemptsBloc`), so re-selecting the tab is safe to fire freely.
class QuizAttemptsStarted extends QuizAttemptsEvent {
  const QuizAttemptsStarted();
}

class QuizAttemptsRefreshRequested extends QuizAttemptsEvent {
  const QuizAttemptsRefreshRequested();
}

class QuizAttemptsDismissRequested extends QuizAttemptsEvent {
  const QuizAttemptsDismissRequested(this.solverUid);

  final String solverUid;

  @override
  List<Object?> get props => [solverUid];
}
