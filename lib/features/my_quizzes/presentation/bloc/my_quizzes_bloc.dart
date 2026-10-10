import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/my_quizzes_repository.dart';
import 'my_quizzes_event.dart';
import 'my_quizzes_state.dart';

class MyQuizzesBloc extends Bloc<MyQuizzesEvent, MyQuizzesState> {
  MyQuizzesBloc(this._repository) : super(const MyQuizzesState()) {
    on<MyQuizzesStarted>(_onStarted);
    on<MyQuizzesRefreshRequested>(_onRefreshRequested);
    on<MyQuizzesActivateRequested>(_onActivateRequested);
    on<MyQuizzesDeleteRequested>(_onDeleteRequested);
  }

  final MyQuizzesRepository _repository;

  /// Cache-first: a plain page open never hits Firestore once something's
  /// been cached — only an explicit [MyQuizzesRefreshRequested] (pull-to-
  /// refresh, or the follow-up after activate/delete/create-or-edit-via-
  /// `publishQuiz` below) does a real fetch.
  Future<void> _onStarted(
    MyQuizzesStarted event,
    Emitter<MyQuizzesState> emit,
  ) async {
    final cached = _repository.readCachedQuizzes();
    if (cached != null) {
      emit(state.copyWith(quizzes: cached, isLoading: false, clearFailure: true));
      return;
    }
    await _load(emit);
  }

  Future<void> _onRefreshRequested(
    MyQuizzesRefreshRequested event,
    Emitter<MyQuizzesState> emit,
  ) async {
    await _load(emit);
  }

  Future<void> _load(Emitter<MyQuizzesState> emit) async {
    emit(state.copyWith(isLoading: true, clearFailure: true));
    final result = await _repository.fetchMyQuizzes();
    result.when(
      ok: (quizzes) => emit(state.copyWith(quizzes: quizzes, isLoading: false)),
      err: (failure) => emit(state.copyWith(isLoading: false, failure: failure)),
    );
  }

  Future<void> _onActivateRequested(MyQuizzesActivateRequested event, Emitter<MyQuizzesState> emit) async {
    emit(state.copyWith(busyQuizId: event.quizId, clearActionFailure: true));
    final result = await _repository.activateQuiz(event.quizId);
    await result.when(
      ok: (_) async {
        final refreshed = await _repository.fetchMyQuizzes();
        refreshed.when(
          ok: (quizzes) => emit(state.copyWith(quizzes: quizzes, clearBusyQuizId: true)),
          err: (failure) => emit(state.copyWith(clearBusyQuizId: true, actionFailure: failure)),
        );
      },
      err: (failure) async => emit(state.copyWith(clearBusyQuizId: true, actionFailure: failure)),
    );
  }

  Future<void> _onDeleteRequested(MyQuizzesDeleteRequested event, Emitter<MyQuizzesState> emit) async {
    emit(state.copyWith(busyQuizId: event.quizId, clearActionFailure: true));
    final result = await _repository.deleteQuiz(event.quizId);
    await result.when(
      ok: (_) async {
        final refreshed = await _repository.fetchMyQuizzes();
        refreshed.when(
          ok: (quizzes) => emit(state.copyWith(quizzes: quizzes, clearBusyQuizId: true)),
          err: (failure) => emit(state.copyWith(clearBusyQuizId: true, actionFailure: failure)),
        );
      },
      err: (failure) async => emit(state.copyWith(clearBusyQuizId: true, actionFailure: failure)),
    );
  }
}
