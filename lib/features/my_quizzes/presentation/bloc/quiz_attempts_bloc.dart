import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/my_quizzes_repository.dart';
import 'quiz_attempts_event.dart';
import 'quiz_attempts_state.dart';

class QuizAttemptsBloc extends Bloc<QuizAttemptsEvent, QuizAttemptsState> {
  QuizAttemptsBloc(this._repository) : super(const QuizAttemptsState()) {
    on<QuizAttemptsStarted>(_onStarted);
    on<QuizAttemptsRefreshRequested>(_onRefreshRequested);
    on<QuizAttemptsDismissRequested>(_onDismissRequested);
  }

  final MyQuizzesRepository _repository;

  Future<void> _onStarted(
    QuizAttemptsStarted event,
    Emitter<QuizAttemptsState> emit,
  ) async {
    if (state.hasLoaded || state.isLoading) return;
    await _load(emit);
  }

  Future<void> _onRefreshRequested(
    QuizAttemptsRefreshRequested event,
    Emitter<QuizAttemptsState> emit,
  ) async {
    await _load(emit);
  }

  Future<void> _load(Emitter<QuizAttemptsState> emit) async {
    emit(state.copyWith(isLoading: true, clearFailure: true));
    final result = await _repository.fetchQuizAttemptCandidates();
    result.when(
      ok: (candidates) => emit(
        state.copyWith(
          candidates: candidates,
          isLoading: false,
          hasLoaded: true,
        ),
      ),
      err: (failure) => emit(
        state.copyWith(isLoading: false, hasLoaded: true, failure: failure),
      ),
    );
  }

  Future<void> _onDismissRequested(
    QuizAttemptsDismissRequested event,
    Emitter<QuizAttemptsState> emit,
  ) async {
    emit(
      state.copyWith(busySolverUid: event.solverUid, clearActionFailure: true),
    );
    final result = await _repository.dismissAttemptCandidate(event.solverUid);
    result.when(
      // Removed locally right away rather than waiting on a refetch — the
      // whole point of "remove" is the card disappearing immediately.
      ok: (_) => emit(
        state.copyWith(
          candidates: state.candidates
              .where((c) => c.candidate.uid != event.solverUid)
              .toList(),
          clearBusySolverUid: true,
        ),
      ),
      err: (failure) => emit(
        state.copyWith(clearBusySolverUid: true, actionFailure: failure),
      ),
    );
  }
}
