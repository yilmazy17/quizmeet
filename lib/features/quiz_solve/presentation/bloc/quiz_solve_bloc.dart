import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../services/remote_config_service.dart';
import '../../domain/entities/submitted_answer.dart';
import '../../domain/repositories/quiz_solve_repository.dart';
import 'quiz_solve_event.dart';
import 'quiz_solve_state.dart';

class QuizSolveBloc extends Bloc<QuizSolveEvent, QuizSolveState> {
  QuizSolveBloc(this._repository, this._remoteConfigService) : super(const QuizSolveState()) {
    on<QuizSolveStarted>(_onStarted);
    on<QuizSolveOptionSelected>(_onOptionSelected);
    on<QuizSolveNextRequested>(_onNextRequested);
  }

  final QuizSolveRepository _repository;
  final RemoteConfigService _remoteConfigService;
  final _random = Random();

  /// Also how a "Retry" re-solves in place after the failed-result view
  /// (see `QuizSolvePage`'s failed-result actions) — re-dispatched on the
  /// same bloc instance rather than pushing a fresh page, so this has to
  /// explicitly clear the previous attempt's `result`/`actionFailure`/
  /// selections, none of which `copyWith`'s normal "keep unless passed"
  /// merge would otherwise touch. `retryUsed` only ever flips false->true
  /// (never reset) so a later non-retry `_onStarted` call can't un-set it.
  Future<void> _onStarted(QuizSolveStarted event, Emitter<QuizSolveState> emit) async {
    final enforceAttemptLimits =
        await _remoteConfigService.getBool('quizSolve', 'enforceAttemptLimits', defaultValue: true);
    emit(state.copyWith(
      isLoading: true,
      clearResult: true,
      clearActionFailure: true,
      clearLoadFailure: true,
      retryUsed: event.isRetry ? true : null,
      enforceAttemptLimits: enforceAttemptLimits,
    ));
    final result = await _repository.loadQuiz(targetId: event.targetId, targetDisplayName: event.targetDisplayName);
    result.when(
      ok: (quiz) {
        final optionOrder = <int, List<int>>{
          for (var i = 0; i < quiz.questions.length; i++)
            i: (List.generate(quiz.questions[i].options.length, (j) => j)..shuffle(_random)),
        };
        emit(state.copyWith(
          isLoading: false,
          quiz: quiz,
          optionOrder: optionOrder,
          currentIndex: 0,
          selectedDisplayIndex: const {},
        ));
      },
      err: (failure) => emit(state.copyWith(isLoading: false, loadFailure: failure)),
    );
  }

  void _onOptionSelected(QuizSolveOptionSelected event, Emitter<QuizSolveState> emit) {
    emit(state.copyWith(
      selectedDisplayIndex: {...state.selectedDisplayIndex, state.currentIndex: event.displayIndex},
    ));
  }

  Future<void> _onNextRequested(QuizSolveNextRequested event, Emitter<QuizSolveState> emit) async {
    if (!state.canProceed) return;
    if (!state.isLastQuestion) {
      emit(state.copyWith(currentIndex: state.currentIndex + 1));
      return;
    }

    final quiz = state.quiz;
    if (quiz == null) return;
    emit(state.copyWith(isSubmitting: true, clearActionFailure: true));

    final answers = [
      for (var i = 0; i < quiz.questions.length; i++)
        SubmittedAnswer(
          questionId: quiz.questions[i].id,
          selectedOptionIndex: state.optionOrder[i]![state.selectedDisplayIndex[i]!],
        ),
    ];
    final result = await _repository.submitAttempt(targetId: quiz.targetId, answers: answers);
    result.when(
      ok: (attemptResult) => emit(state.copyWith(isSubmitting: false, result: attemptResult)),
      err: (failure) => emit(state.copyWith(isSubmitting: false, actionFailure: failure)),
    );
  }
}
