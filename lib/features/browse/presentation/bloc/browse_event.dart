import 'package:equatable/equatable.dart';

import '../../../../shared/domain/quiz_language.dart';

sealed class BrowseEvent extends Equatable {
  const BrowseEvent();

  @override
  List<Object?> get props => [];
}

class BrowseStarted extends BrowseEvent {
  const BrowseStarted();
}

class BrowseRefreshRequested extends BrowseEvent {
  const BrowseRefreshRequested();
}

class BrowseNextCandidateRequested extends BrowseEvent {
  const BrowseNextCandidateRequested();
}

class BrowseDistanceRangeChanged extends BrowseEvent {
  const BrowseDistanceRangeChanged({
    required this.minDistanceKm,
    required this.maxDistanceKm,
  });

  final int minDistanceKm;
  final int maxDistanceKm;

  @override
  List<Object?> get props => [minDistanceKm, maxDistanceKm];
}

class BrowseAgeRangeChanged extends BrowseEvent {
  const BrowseAgeRangeChanged({
    required this.minAgeYears,
    required this.maxAgeYears,
  });

  final int minAgeYears;
  final int maxAgeYears;

  @override
  List<Object?> get props => [minAgeYears, maxAgeYears];
}

class BrowseQuizLanguagesChanged extends BrowseEvent {
  const BrowseQuizLanguagesChanged(this.languages);

  final Set<QuizLanguage> languages;

  @override
  List<Object?> get props => [languages];
}
