import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/quiz_attempt_result.dart';
import '../../domain/entities/quiz_to_solve.dart';

class QuizSolveState extends Equatable {
  const QuizSolveState({
    this.isLoading = true,
    this.quiz,
    this.loadFailure,
    this.currentIndex = 0,
    this.optionOrder = const {},
    this.selectedDisplayIndex = const {},
    this.isSubmitting = false,
    this.result,
    this.actionFailure,
    this.retryUsed = false,
    this.enforceAttemptLimits = true,
  });

  final bool isLoading;
  final QuizToSolve? quiz;
  final Failure? loadFailure;

  final int currentIndex;

  /// questionIndex -> shuffled option positions, each value the index into
  /// that question's original `options` list. Generated once when the quiz
  /// loads so option order stays put while paging back and forth, but is
  /// freshly randomized on every new `loadQuiz` (i.e. every render/attempt).
  final Map<int, List<int>> optionOrder;

  /// questionIndex -> tapped position within `optionOrder[questionIndex]`.
  final Map<int, int> selectedDisplayIndex;

  final bool isSubmitting;
  final QuizAttemptResult? result;

  /// Terminal submission failure (cooldown active, attempt cap reached, an
  /// already-pending attempt, or the quiz stopped being active mid-flow).
  final Failure? actionFailure;

  /// True once a paid/premium retry has been used against this target in
  /// this session (see `QuizSolveStarted.isRetry`) — caps the UI to a
  /// single retry regardless of the server's higher attempt cap, so
  /// `_ResultView` stops offering "Retry" after this and only shows the
  /// failed message + Done, once [enforceAttemptLimits] is also true.
  final bool retryUsed;

  /// Mirrors `constants/quizSolve.enforceAttemptLimits` (see
  /// `RemoteConfigService` and `submitQuizAttempt`'s server-side use of the
  /// same flag) — defaults to `true` (enforced/safe) until the real value
  /// loads, same default the Cloud Function falls back to.
  final bool enforceAttemptLimits;

  bool get isLastQuestion => quiz != null && currentIndex == quiz!.questions.length - 1;

  bool get canProceed => selectedDisplayIndex.containsKey(currentIndex);

  QuizSolveState copyWith({
    bool? isLoading,
    QuizToSolve? quiz,
    Failure? loadFailure,
    bool clearLoadFailure = false,
    int? currentIndex,
    Map<int, List<int>>? optionOrder,
    Map<int, int>? selectedDisplayIndex,
    bool? isSubmitting,
    QuizAttemptResult? result,
    bool clearResult = false,
    Failure? actionFailure,
    bool clearActionFailure = false,
    bool? retryUsed,
    bool? enforceAttemptLimits,
  }) {
    return QuizSolveState(
      isLoading: isLoading ?? this.isLoading,
      quiz: quiz ?? this.quiz,
      loadFailure: clearLoadFailure ? null : (loadFailure ?? this.loadFailure),
      currentIndex: currentIndex ?? this.currentIndex,
      optionOrder: optionOrder ?? this.optionOrder,
      selectedDisplayIndex: selectedDisplayIndex ?? this.selectedDisplayIndex,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      result: clearResult ? null : (result ?? this.result),
      actionFailure: clearActionFailure ? null : (actionFailure ?? this.actionFailure),
      retryUsed: retryUsed ?? this.retryUsed,
      enforceAttemptLimits: enforceAttemptLimits ?? this.enforceAttemptLimits,
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        quiz,
        loadFailure,
        currentIndex,
        optionOrder,
        selectedDisplayIndex,
        isSubmitting,
        result,
        actionFailure,
        retryUsed,
        enforceAttemptLimits,
      ];
}
