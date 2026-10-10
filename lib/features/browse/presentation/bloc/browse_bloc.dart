import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/browse_candidate.dart';
import '../../domain/repositories/browse_repository.dart';
import 'browse_event.dart';
import 'browse_state.dart';

class BrowseBloc extends Bloc<BrowseEvent, BrowseState> {
  BrowseBloc(this._repository) : super(const BrowseState()) {
    on<BrowseStarted>(_onStarted);
    on<BrowseRefreshRequested>(_onRefresh);
    on<BrowseNextCandidateRequested>(_onNextCandidate);
    on<BrowseDistanceRangeChanged>(_onDistanceRangeChanged);
    on<BrowseAgeRangeChanged>(_onAgeRangeChanged);
    on<BrowseQuizLanguagesChanged>(_onQuizLanguagesChanged);
  }

  final BrowseRepository _repository;

  Future<void> _onStarted(
    BrowseStarted event,
    Emitter<BrowseState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearFailure: true));
    var minDistanceKm = state.minDistanceKm;
    var maxDistanceKm = state.maxDistanceKm;
    var minAgeYears = state.minAgeYears;
    var maxAgeYears = state.maxAgeYears;
    var quizLanguages = state.quizLanguages;

    final distanceResult = await _repository.fetchDistanceRange();
    distanceResult.when(
      ok: (range) {
        minDistanceKm = range.$1;
        maxDistanceKm = range.$2;
      },
      err: (_) {},
    );
    final ageResult = await _repository.fetchAgeRange();
    ageResult.when(
      ok: (range) {
        minAgeYears = range.$1;
        maxAgeYears = range.$2;
      },
      err: (_) {},
    );
    final languagesResult = await _repository.fetchQuizLanguages();
    languagesResult.when(
      ok: (languages) => quizLanguages = languages,
      err: (_) {},
    );

    final result = await _repository.fetchCandidates(
      minDistanceKm: minDistanceKm,
      maxDistanceKm: maxDistanceKm,
      minAgeYears: minAgeYears,
      maxAgeYears: maxAgeYears,
      quizLanguages: quizLanguages,
    );
    result.when(
      ok: (candidates) => emit(
        state.copyWith(
          candidates: candidates,
          currentCandidateIndex: 0,
          isLoading: false,
          minDistanceKm: minDistanceKm,
          maxDistanceKm: maxDistanceKm,
          minAgeYears: minAgeYears,
          maxAgeYears: maxAgeYears,
          quizLanguages: quizLanguages,
        ),
      ),
      err: (failure) => emit(
        state.copyWith(
          isLoading: false,
          failure: failure,
          minDistanceKm: minDistanceKm,
          maxDistanceKm: maxDistanceKm,
          minAgeYears: minAgeYears,
          maxAgeYears: maxAgeYears,
          quizLanguages: quizLanguages,
        ),
      ),
    );
  }

  Future<void> _onRefresh(
    BrowseRefreshRequested event,
    Emitter<BrowseState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearFailure: true));
    final result = await _repository.fetchCandidates(
      minDistanceKm: state.minDistanceKm,
      maxDistanceKm: state.maxDistanceKm,
      minAgeYears: state.minAgeYears,
      maxAgeYears: state.maxAgeYears,
      quizLanguages: state.quizLanguages,
    );
    result.when(
      ok: (candidates) => emit(
        state.copyWith(
          candidates: candidates,
          currentCandidateIndex: 0,
          isLoading: false,
        ),
      ),
      err: (failure) =>
          emit(state.copyWith(isLoading: false, failure: failure)),
    );
  }

  Future<void> _onDistanceRangeChanged(
    BrowseDistanceRangeChanged event,
    Emitter<BrowseState> emit,
  ) async {
    emit(
      state.copyWith(
        minDistanceKm: event.minDistanceKm,
        maxDistanceKm: event.maxDistanceKm,
        isLoading: true,
        clearFailure: true,
      ),
    );
    unawaited(
      _repository.saveDistanceRange(
        minDistanceKm: event.minDistanceKm,
        maxDistanceKm: event.maxDistanceKm,
      ),
    );
    final result = await _repository.fetchCandidates(
      minDistanceKm: event.minDistanceKm,
      maxDistanceKm: event.maxDistanceKm,
      minAgeYears: state.minAgeYears,
      maxAgeYears: state.maxAgeYears,
      quizLanguages: state.quizLanguages,
    );
    result.when(
      ok: (candidates) => emit(
        state.copyWith(
          candidates: candidates,
          currentCandidateIndex: 0,
          isLoading: false,
        ),
      ),
      err: (failure) =>
          emit(state.copyWith(isLoading: false, failure: failure)),
    );
  }

  Future<void> _onAgeRangeChanged(
    BrowseAgeRangeChanged event,
    Emitter<BrowseState> emit,
  ) async {
    emit(
      state.copyWith(
        minAgeYears: event.minAgeYears,
        maxAgeYears: event.maxAgeYears,
        isLoading: true,
        clearFailure: true,
      ),
    );
    unawaited(
      _repository.saveAgeRange(
        minAgeYears: event.minAgeYears,
        maxAgeYears: event.maxAgeYears,
      ),
    );
    final result = await _repository.fetchCandidates(
      minDistanceKm: state.minDistanceKm,
      maxDistanceKm: state.maxDistanceKm,
      minAgeYears: event.minAgeYears,
      maxAgeYears: event.maxAgeYears,
      quizLanguages: state.quizLanguages,
    );
    result.when(
      ok: (candidates) => emit(
        state.copyWith(
          candidates: candidates,
          currentCandidateIndex: 0,
          isLoading: false,
        ),
      ),
      err: (failure) =>
          emit(state.copyWith(isLoading: false, failure: failure)),
    );
  }

  Future<void> _onQuizLanguagesChanged(
    BrowseQuizLanguagesChanged event,
    Emitter<BrowseState> emit,
  ) async {
    if (event.languages.isEmpty) return;
    emit(
      state.copyWith(
        quizLanguages: event.languages,
        isLoading: true,
        clearFailure: true,
      ),
    );
    unawaited(_repository.saveQuizLanguages(event.languages));
    final result = await _repository.fetchCandidates(
      minDistanceKm: state.minDistanceKm,
      maxDistanceKm: state.maxDistanceKm,
      minAgeYears: state.minAgeYears,
      maxAgeYears: state.maxAgeYears,
      quizLanguages: event.languages,
    );
    result.when(
      ok: (candidates) => emit(
        state.copyWith(
          candidates: candidates,
          currentCandidateIndex: 0,
          isLoading: false,
        ),
      ),
      err: (failure) =>
          emit(state.copyWith(isLoading: false, failure: failure)),
    );
  }

  Future<void> _onNextCandidate(
    BrowseNextCandidateRequested event,
    Emitter<BrowseState> emit,
  ) async {
    if (state.candidates.isEmpty || state.isLoading) return;

    final currentCandidate = state.candidates[state.currentCandidateIndex.clamp(
      0,
      state.candidates.length - 1,
    )];
    emit(state.copyWith(isLoading: true, clearFailure: true));

    final result = await _repository.fetchCandidates(
      minDistanceKm: state.minDistanceKm,
      maxDistanceKm: state.maxDistanceKm,
      minAgeYears: state.minAgeYears,
      maxAgeYears: state.maxAgeYears,
      quizLanguages: state.quizLanguages,
    );

    result.when(
      ok: (freshCandidates) {
        // Keep the current rotation stable, but append candidates that became
        // eligible since the last fetch (for example after photo approval).
        // Existing entries are replaced with their freshly fetched versions.
        final freshByUid = {
          for (final candidate in freshCandidates) candidate.uid: candidate,
        };
        final mergedCandidates = <BrowseCandidate>[
          for (final candidate in state.candidates)
            if (freshByUid.containsKey(candidate.uid))
              freshByUid.remove(candidate.uid)!,
          ...freshByUid.values,
        ];

        final currentIndex = mergedCandidates.indexWhere(
          (candidate) => candidate.uid == currentCandidate.uid,
        );
        final nextIndex = mergedCandidates.isEmpty
            ? 0
            : currentIndex < 0
            ? 0
            : (currentIndex + 1) % mergedCandidates.length;

        emit(
          state.copyWith(
            candidates: mergedCandidates,
            currentCandidateIndex: nextIndex,
            isLoading: false,
          ),
        );
      },
      err: (failure) {
        // A temporary refresh failure should not make Next unusable.
        emit(
          state.copyWith(
            currentCandidateIndex:
                (state.currentCandidateIndex + 1) % state.candidates.length,
            isLoading: false,
            failure: failure,
          ),
        );
      },
    );
  }
}
