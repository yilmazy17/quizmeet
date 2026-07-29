import '../../../../core/utils/result.dart';
import '../entities/browse_candidate.dart';

abstract class BrowseRepository {
  /// Up to 10 candidates the current user can solve a quiz for, filtered by
  /// the bidirectional gender preference (spec §4 step 1) and ranked by
  /// shared top-level quiz categories, highest first (spec §4 step 2).
  Future<Result<List<BrowseCandidate>>> fetchCandidates();
}
