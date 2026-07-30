import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/friendly_error.dart';
import '../../../../core/utils/result.dart';
import '../../../../services/auth_service.dart';
import '../../../../services/firestore_paths.dart';
import '../../domain/entities/browse_candidate.dart';
import '../../domain/repositories/browse_repository.dart';

class BrowseRepositoryImpl implements BrowseRepository {
  BrowseRepositoryImpl({required AuthService authService, FirebaseFirestore? firestore})
      : _authService = authService,
        _firestore = firestore ?? FirestorePaths.instance;

  final AuthService _authService;
  final FirebaseFirestore _firestore;

  /// Server-side ranking/candidate-pool precomputation is spec'd (§11) as a
  /// Cloud Function, not built yet — this pool size is an MVP stand-in so a
  /// single client read stays cheap while that lands.
  static const _candidatePoolLimit = 200;
  static const _maxResults = 10;

  @override
  Future<Result<List<BrowseCandidate>>> fetchCandidates() async {
    try {
      final uid = _authService.currentUser!.uid;
      final ownSnapshot = await FirestorePaths.userDoc(_firestore, uid).get();
      final own = ownSnapshot.data() ?? const <String, dynamic>{};
      final ownGender = own['gender'] as String?;
      final interestedInGender = own['interestedInGender'] as String?;
      final ownCategoryIds = _stringList(own['activeQuizCategoryIds']).toSet();

      // Age/location range filtering (spec §4 step 1) is left out for now —
      // ageRangePref/locationRangePref are managed from Profile (spec §5),
      // which hasn't shipped, so there's no preference data to filter by
      // yet. Wire this in once Profile lands.
      var query = _firestore.collection(FirestorePaths.users).limit(_candidatePoolLimit);
      if (interestedInGender != null && interestedInGender != 'everyone') {
        query = query.where('gender', isEqualTo: interestedInGender);
      }
      final snapshot = await query.get();

      final candidates = <BrowseCandidate>[];
      for (final doc in snapshot.docs) {
        if (doc.id == uid) continue;
        final data = doc.data();

        final activeQuizId = data['activeQuizId'] as String?;
        if (activeQuizId == null || activeQuizId.isEmpty) continue;

        final meetableByGender = data['meetableByGender'] as String? ?? 'everyone';
        if (meetableByGender != 'everyone' && meetableByGender != ownGender) continue;

        final candidateCategoryIds = _stringList(data['activeQuizCategoryIds']).toSet();
        final name = data['name'] as String?;

        candidates.add(BrowseCandidate(
          uid: doc.id,
          displayName: (name != null && name.trim().isNotEmpty) ? name.trim() : doc.id,
          commonCategoryCount: ownCategoryIds.intersection(candidateCategoryIds).length,
          activeQuizId: activeQuizId,
        ));
      }

      candidates.sort((a, b) => b.commonCategoryCount.compareTo(a.commonCategoryCount));
      return Ok(candidates.take(_maxResults).toList());
    } on FirebaseException catch (e, st) {
      return Err(
        FriendlyError.from(e, st, context: 'fetch-candidates', fallback: UnknownFailure(e.message ?? e.code)),
      );
    } catch (e, st) {
      return Err(FriendlyError.from(e, st, context: 'fetch-candidates-failed'));
    }
  }

  List<String> _stringList(Object? value) =>
      (value as List<dynamic>? ?? const []).map((e) => e.toString()).toList();
}
