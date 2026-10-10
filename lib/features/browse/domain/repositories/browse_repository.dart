import '../../../../core/utils/result.dart';
import '../../../../shared/domain/quiz_language.dart';
import '../entities/browse_candidate.dart';

abstract class BrowseRepository {
  /// Up to 10 candidates the current user can solve a quiz for, filtered by
  /// the bidirectional gender preference (spec §4 step 1), the
  /// [minDistanceKm]..[maxDistanceKm] band (skipped if either side has no
  /// saved location), and the [minAgeYears]..[maxAgeYears] band (skipped if
  /// the candidate has no saved birthday). Ranked purely by shared
  /// top-level quiz categories, highest first — these are filters only,
  /// never sort keys, so a zero-shared-category candidate inside both bands
  /// is never excluded.
  Future<Result<List<BrowseCandidate>>> fetchCandidates({
    required int minDistanceKm,
    required int maxDistanceKm,
    required int minAgeYears,
    required int maxAgeYears,
    required Set<QuizLanguage> quizLanguages,
  });

  /// Reads `users/{uid}.minDistanceKm`/`.maxDistanceKm`, defaulting to
  /// [kDefaultMinDistanceKm]/[kDefaultMaxDistanceKm] if unset.
  Future<Result<(int minDistanceKm, int maxDistanceKm)>> fetchDistanceRange();

  Future<Result<void>> saveDistanceRange({
    required int minDistanceKm,
    required int maxDistanceKm,
  });

  /// Reads `users/{uid}.minAgeYears`/`.maxAgeYears`, defaulting to
  /// [kDefaultMinAgeYears]/[kDefaultMaxAgeYears] if unset.
  Future<Result<(int minAgeYears, int maxAgeYears)>> fetchAgeRange();

  Future<Result<void>> saveAgeRange({
    required int minAgeYears,
    required int maxAgeYears,
  });

  /// Quiz languages shown in Discover. Defaults to every supported language.
  Future<Result<Set<QuizLanguage>>> fetchQuizLanguages();

  Future<Result<void>> saveQuizLanguages(Set<QuizLanguage> languages);
}
