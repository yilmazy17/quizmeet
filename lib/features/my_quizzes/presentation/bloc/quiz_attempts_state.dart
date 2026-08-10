import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/quiz_attempt_candidate.dart';

class QuizAttemptsState extends Equatable {
  const QuizAttemptsState({
    this.hasLoaded = false,
    this.isLoading = false,
    this.candidates = const [],
    this.failure,
    this.busySolverUid,
    this.actionFailure,
  });

  /// True once a fetch has completed at least once this session — lets the
  /// tab tell "never fetched yet" apart from "fetched and empty" without a
  /// separate loading flicker every time the tab is reselected.
  final bool hasLoaded;
  final bool isLoading;
  final List<QuizAttemptCandidate> candidates;
  final Failure? failure;

  /// The solver currently being dismissed, if any — disables that card's
  /// buttons while the action is in flight.
  final String? busySolverUid;

  /// Set when a dismiss action itself fails (distinct from [failure],
  /// which is about the list fetch).
  final Failure? actionFailure;

  QuizAttemptsState copyWith({
    bool? hasLoaded,
    bool? isLoading,
    List<QuizAttemptCandidate>? candidates,
    Failure? failure,
    bool clearFailure = false,
    String? busySolverUid,
    bool clearBusySolverUid = false,
    Failure? actionFailure,
    bool clearActionFailure = false,
  }) {
    return QuizAttemptsState(
      hasLoaded: hasLoaded ?? this.hasLoaded,
      isLoading: isLoading ?? this.isLoading,
      candidates: candidates ?? this.candidates,
      failure: clearFailure ? null : (failure ?? this.failure),
      busySolverUid: clearBusySolverUid
          ? null
          : (busySolverUid ?? this.busySolverUid),
      actionFailure: clearActionFailure
          ? null
          : (actionFailure ?? this.actionFailure),
    );
  }

  @override
  List<Object?> get props => [
    hasLoaded,
    isLoading,
    candidates,
    failure,
    busySolverUid,
    actionFailure,
  ];
}
