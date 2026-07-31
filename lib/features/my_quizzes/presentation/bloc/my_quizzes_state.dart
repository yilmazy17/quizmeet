import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';
import '../../../quiz_builder/domain/entities/quiz_draft.dart';
import '../../domain/entities/my_quiz_summary.dart';

class MyQuizzesState extends Equatable {
  const MyQuizzesState({
    this.isLoading = false,
    this.quizzes = const [],
    this.failure,
    this.busyQuizId,
    this.actionFailure,
  });

  final bool isLoading;
  final List<MyQuizSummary> quizzes;
  final Failure? failure;

  /// The quiz currently being activated/deleted, if any — disables that
  /// card's buttons while the action is in flight.
  final String? busyQuizId;

  /// Set when an activate/delete action itself fails (distinct from
  /// [failure], which is about the list fetch).
  final Failure? actionFailure;

  MyQuizSummary? get activeQuiz {
    for (final quiz in quizzes) {
      if (quiz.isActive) return quiz;
    }
    return null;
  }

  /// Active quiz first, then the rest in their existing (newest-first)
  /// order — there's no separate "past quizzes" concept anymore, just one
  /// list with the active quiz pinned to the top.
  List<MyQuizSummary> get orderedQuizzes {
    final active = activeQuiz;
    if (active == null) return quizzes;
    return [active, ...quizzes.where((q) => q.quizId != active.quizId)];
  }

  bool get canAddMore => quizzes.length < kMaxQuizzesPerOwner;

  MyQuizzesState copyWith({
    bool? isLoading,
    List<MyQuizSummary>? quizzes,
    Failure? failure,
    bool clearFailure = false,
    String? busyQuizId,
    bool clearBusyQuizId = false,
    Failure? actionFailure,
    bool clearActionFailure = false,
  }) {
    return MyQuizzesState(
      isLoading: isLoading ?? this.isLoading,
      quizzes: quizzes ?? this.quizzes,
      failure: clearFailure ? null : (failure ?? this.failure),
      busyQuizId: clearBusyQuizId ? null : (busyQuizId ?? this.busyQuizId),
      actionFailure: clearActionFailure ? null : (actionFailure ?? this.actionFailure),
    );
  }

  @override
  List<Object?> get props => [isLoading, quizzes, failure, busyQuizId, actionFailure];
}
