import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/browse_candidate.dart';
import '../../../../shared/domain/quiz_language.dart';

class BrowseState extends Equatable {
  const BrowseState({
    this.isLoading = false,
    this.candidates = const [],
    this.currentCandidateIndex = 0,
    this.failure,
    this.minDistanceKm = kDefaultMinDistanceKm,
    this.maxDistanceKm = kDefaultMaxDistanceKm,
    this.minAgeYears = kDefaultMinAgeYears,
    this.maxAgeYears = kDefaultMaxAgeYears,
    this.quizLanguages = const {QuizLanguage.turkish, QuizLanguage.english},
  });

  final bool isLoading;
  final List<BrowseCandidate> candidates;
  final int currentCandidateIndex;
  final Failure? failure;
  final int minDistanceKm;
  final int maxDistanceKm;
  final int minAgeYears;
  final int maxAgeYears;
  final Set<QuizLanguage> quizLanguages;

  BrowseState copyWith({
    bool? isLoading,
    List<BrowseCandidate>? candidates,
    int? currentCandidateIndex,
    Failure? failure,
    bool clearFailure = false,
    int? minDistanceKm,
    int? maxDistanceKm,
    int? minAgeYears,
    int? maxAgeYears,
    Set<QuizLanguage>? quizLanguages,
  }) {
    return BrowseState(
      isLoading: isLoading ?? this.isLoading,
      candidates: candidates ?? this.candidates,
      currentCandidateIndex:
          currentCandidateIndex ?? this.currentCandidateIndex,
      failure: clearFailure ? null : (failure ?? this.failure),
      minDistanceKm: minDistanceKm ?? this.minDistanceKm,
      maxDistanceKm: maxDistanceKm ?? this.maxDistanceKm,
      minAgeYears: minAgeYears ?? this.minAgeYears,
      maxAgeYears: maxAgeYears ?? this.maxAgeYears,
      quizLanguages: quizLanguages ?? this.quizLanguages,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    candidates,
    currentCandidateIndex,
    failure,
    minDistanceKm,
    maxDistanceKm,
    minAgeYears,
    maxAgeYears,
    quizLanguages,
  ];
}
