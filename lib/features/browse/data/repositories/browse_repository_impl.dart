import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/widgets.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/friendly_error.dart';
import '../../../../core/utils/result.dart';
import '../../../../services/auth_service.dart';
import '../../../../services/firestore_paths.dart';
import '../../../../services/remote_config_service.dart';
import '../../../../shared/domain/quiz_language.dart';
import '../../../../shared/domain/user_photo.dart';
import '../../domain/entities/browse_candidate.dart';
import '../../domain/repositories/browse_repository.dart';
import '../browse_candidate_mapper.dart';

class BrowseRepositoryImpl implements BrowseRepository {
  BrowseRepositoryImpl({
    required AuthService authService,
    required RemoteConfigService remoteConfigService,
    FirebaseFirestore? firestore,
  }) : _authService = authService,
       _remoteConfigService = remoteConfigService,
       _firestore = firestore ?? FirestorePaths.instance;

  final AuthService _authService;
  final RemoteConfigService _remoteConfigService;
  final FirebaseFirestore _firestore;

  /// Server-side ranking/candidate-pool precomputation is spec'd (§11) as a
  /// Cloud Function, not built yet — this pool size is an MVP stand-in so a
  /// single client read stays cheap while that lands.
  static const _candidatePoolLimit = 200;
  static const _maxResults = 10;

  /// Mirrors `submitQuizAttempt`'s `MAX_ATTEMPTS_PER_PAIR` (functions/src/
  /// index.ts) — once every attempt against a target's current quiz is
  /// used up, solving it again is impossible, so surfacing them in Browse
  /// is a dead end that just errors on tap.
  static const _maxAttemptsPerPair = 3;

  @override
  Future<Result<List<BrowseCandidate>>> fetchCandidates({
    required int minDistanceKm,
    required int maxDistanceKm,
    required int minAgeYears,
    required int maxAgeYears,
    required Set<QuizLanguage> quizLanguages,
  }) async {
    try {
      final uid = _authService.currentUser!.uid;
      final ownSnapshot = await FirestorePaths.userDoc(_firestore, uid).get();
      final own = ownSnapshot.data() ?? const <String, dynamic>{};
      final ownGender = own['gender'] as String?;
      final interestedInGender = own['interestedInGender'] as String?;
      final ownCategoryIds = _stringList(own['activeQuizCategoryIds']).toSet();
      final ownLocation = own['location'] as GeoPoint?;
      
      // Already-matched people move to Chat, not Browse — bidirectional: a
      // match is live whether *we* solved *their* quiz (we're solverId) or
      // *they* solved *ours* (we're targetId), and either side should stop
      // seeing the other in Browse — otherwise the target of a live match
      // could still independently go solve the solver's quiz too, creating
      // a redundant second match. "Live" = passed and not yet
      // expired/failed (see `submitQuizAttempt`'s `hasActivePending`,
      // the same condition from the solver's side).
      final asSolverSnapshot = await _firestore
          .collection(FirestorePaths.quizAttempts)
          .where('solverId', isEqualTo: uid)
          .where('passed', isEqualTo: true)
          .where('status', isEqualTo: 'pendingReply')
          .get();
      final asTargetSnapshot = await _firestore
          .collection(FirestorePaths.quizAttempts)
          .where('targetId', isEqualTo: uid)
          .where('passed', isEqualTo: true)
          .where('status', isEqualTo: 'pendingReply')
          .get();
      final matchedTargetIds = {
        ...asSolverSnapshot.docs.map((d) => d.data()['targetId'] as String),
        ...asTargetSnapshot.docs.map((d) => d.data()['solverId'] as String),
      };

      // Mirrors `submitQuizAttempt`'s pending/cap/cooldown gate server-side
      // (functions/src/index.ts) so Browse doesn't surface a candidate
      // who'd immediately error out on tap — a fresh cap/cooldown per
      // "targetId|quizId" pair, same scoping the server uses, so a target
      // republishing a new quiz naturally resets it. Skipped entirely under
      // the `enforceAttemptLimits: false` testing toggle, matching the
      // server bypassing the same checks in that mode.
      final enforceAttemptLimits = await _remoteConfigService.getBool(
        'quizSolve',
        'enforceAttemptLimits',
        defaultValue: true,
      );
      final attemptCounts = <String, int>{};
      final latestCooldownUntil = <String, Timestamp>{};
      if (enforceAttemptLimits) {
        final attemptsSnapshot = await _firestore
            .collection(FirestorePaths.quizAttempts)
            .where('solverId', isEqualTo: uid)
            .get();
        for (final attemptDoc in attemptsSnapshot.docs) {
          final attemptData = attemptDoc.data();
          final attemptTargetId = attemptData['targetId'] as String?;
          final attemptQuizId = attemptData['quizId'] as String?;
          if (attemptTargetId == null || attemptQuizId == null) continue;
          final key = '$attemptTargetId|$attemptQuizId';
          attemptCounts[key] = (attemptCounts[key] ?? 0) + 1;
          final cooldownUntil = attemptData['cooldownUntil'] as Timestamp?;
          if (cooldownUntil == null) continue;
          final current = latestCooldownUntil[key];
          if (current == null || cooldownUntil.compareTo(current) > 0) {
            latestCooldownUntil[key] = cooldownUntil;
          }
        }
      }

      var query = _firestore
          .collection(FirestorePaths.users)
          .limit(_candidatePoolLimit);
      if (interestedInGender != null && interestedInGender != 'everyone') {
        query = query.where('gender', isEqualTo: interestedInGender);
      }
      final snapshot = await query.get();

      final candidates = <BrowseCandidate>[];
      for (final doc in snapshot.docs) {
        if (doc.id == uid) continue;
        if (matchedTargetIds.contains(doc.id)) continue;
        final data = doc.data();

        // A profile enters Discover only after moderation approves at least
        // one photo. Admin deletion naturally removes it again when no
        // approved photo remains.
        if (verifiedUserPhotosFromFirestore(data['photos']).isEmpty) continue;

        final activeQuizId = data['activeQuizId'] as String?;
        if (activeQuizId == null || activeQuizId.isEmpty) continue;
        final quizLanguage = QuizLanguage.fromCode(data['activeQuizLanguage']);
        if (!quizLanguages.contains(quizLanguage)) continue;

        if (enforceAttemptLimits) {
          final key = '${doc.id}|$activeQuizId';
          final attemptCount = attemptCounts[key] ?? 0;
          final cooldownUntil = latestCooldownUntil[key];
          final cooldownActive =
              cooldownUntil != null &&
              cooldownUntil.toDate().isAfter(DateTime.now());
          if (attemptCount >= _maxAttemptsPerPair || cooldownActive) continue;
        }

        final meetableByGender =
            data['meetableByGender'] as String? ?? 'everyone';
        if (meetableByGender != 'everyone' && meetableByGender != ownGender) {
          continue;
        }

        double? distanceKm;
        final candidateLocation = data['location'] as GeoPoint?;
        if (ownLocation != null && candidateLocation != null) {
          distanceKm =
              Geolocator.distanceBetween(
                ownLocation.latitude,
                ownLocation.longitude,
                candidateLocation.latitude,
                candidateLocation.longitude,
              ) /
              1000;
          if (distanceKm < minDistanceKm || distanceKm > maxDistanceKm) {
            continue;
          }
        }

        final candidateCategoryIds = _stringList(data['activeQuizCategoryIds']);

        final candidate = mapUserDocToBrowseCandidate(
          uid: doc.id,
          data: data,
          commonCategoryCount: ownCategoryIds
              .intersection(candidateCategoryIds.toSet())
              .length,
          categoryIds: candidateCategoryIds,
          activeQuizId: activeQuizId,
          distanceKm: distanceKm,
        );
        final age = candidate.age;
        if (age != null && (age < minAgeYears || age > maxAgeYears)) continue;

        candidates.add(candidate);
      }

      // Distance only decides who's in the pool (the min..max band above);
      // within that pool, ranking is purely by shared categories so a
      // zero-shared-category candidate is never buried or excluded just for
      // being farther away than someone with more overlap.
      candidates.sort(
        (a, b) => b.commonCategoryCount.compareTo(a.commonCategoryCount),
      );
      return Ok(candidates.take(_maxResults).toList());
    } on FirebaseException catch (e, st) {
      return Err(
        FriendlyError.from(
          e,
          st,
          context: 'fetch-candidates',
          fallback: UnknownFailure(e.message ?? e.code),
        ),
      );
    } catch (e, st) {
      return Err(FriendlyError.from(e, st, context: 'fetch-candidates-failed'));
    }
  }

  @override
  Future<Result<(int minDistanceKm, int maxDistanceKm)>>
  fetchDistanceRange() async {
    try {
      final uid = _authService.currentUser!.uid;
      final snapshot = await FirestorePaths.userDoc(_firestore, uid).get();
      final data = snapshot.data();
      final min =
          (data?['minDistanceKm'] as num?)?.toInt() ?? kDefaultMinDistanceKm;
      final max =
          (data?['maxDistanceKm'] as num?)?.toInt() ?? kDefaultMaxDistanceKm;
      return Ok((min, max));
    } on FirebaseException catch (e, st) {
      return Err(
        FriendlyError.from(
          e,
          st,
          context: 'fetch-distance-range',
          fallback: UnknownFailure(e.message ?? e.code),
        ),
      );
    } catch (e, st) {
      return Err(
        FriendlyError.from(e, st, context: 'fetch-distance-range-failed'),
      );
    }
  }

  @override
  Future<Result<void>> saveDistanceRange({
    required int minDistanceKm,
    required int maxDistanceKm,
  }) async {
    try {
      final uid = _authService.currentUser!.uid;
      await FirestorePaths.userDoc(_firestore, uid).set({
        'minDistanceKm': minDistanceKm,
        'maxDistanceKm': maxDistanceKm,
      }, SetOptions(merge: true));
      return const Ok(null);
    } on FirebaseException catch (e, st) {
      return Err(
        FriendlyError.from(
          e,
          st,
          context: 'save-distance-range',
          fallback: UnknownFailure(e.message ?? e.code),
        ),
      );
    } catch (e, st) {
      return Err(
        FriendlyError.from(e, st, context: 'save-distance-range-failed'),
      );
    }
  }

  @override
  Future<Result<(int minAgeYears, int maxAgeYears)>> fetchAgeRange() async {
    try {
      final uid = _authService.currentUser!.uid;
      final snapshot = await FirestorePaths.userDoc(_firestore, uid).get();
      final data = snapshot.data();
      final min =
          (data?['minAgeYears'] as num?)?.toInt() ?? kDefaultMinAgeYears;
      final max =
          (data?['maxAgeYears'] as num?)?.toInt() ?? kDefaultMaxAgeYears;
      return Ok((min, max));
    } on FirebaseException catch (e, st) {
      return Err(
        FriendlyError.from(
          e,
          st,
          context: 'fetch-age-range',
          fallback: UnknownFailure(e.message ?? e.code),
        ),
      );
    } catch (e, st) {
      return Err(FriendlyError.from(e, st, context: 'fetch-age-range-failed'));
    }
  }

  @override
  Future<Result<void>> saveAgeRange({
    required int minAgeYears,
    required int maxAgeYears,
  }) async {
    try {
      final uid = _authService.currentUser!.uid;
      await FirestorePaths.userDoc(_firestore, uid).set({
        'minAgeYears': minAgeYears,
        'maxAgeYears': maxAgeYears,
      }, SetOptions(merge: true));
      return const Ok(null);
    } on FirebaseException catch (e, st) {
      return Err(
        FriendlyError.from(
          e,
          st,
          context: 'save-age-range',
          fallback: UnknownFailure(e.message ?? e.code),
        ),
      );
    } catch (e, st) {
      return Err(FriendlyError.from(e, st, context: 'save-age-range-failed'));
    }
  }

  @override
  Future<Result<Set<QuizLanguage>>> fetchQuizLanguages() async {
    try {
      final uid = _authService.currentUser!.uid;
      final snapshot = await FirestorePaths.userDoc(_firestore, uid).get();
      return Ok(
        QuizLanguage.setFromCodes(snapshot.data()?['browseQuizLanguages']),
      );
    } on FirebaseException catch (e, st) {
      return Err(
        FriendlyError.from(
          e,
          st,
          context: 'fetch-browse-quiz-languages',
          fallback: UnknownFailure(e.message ?? e.code),
        ),
      );
    } catch (e, st) {
      return Err(
        FriendlyError.from(
          e,
          st,
          context: 'fetch-browse-quiz-languages-failed',
        ),
      );
    }
  }

  @override
  Future<Result<void>> saveQuizLanguages(Set<QuizLanguage> languages) async {
    try {
      final uid = _authService.currentUser!.uid;
      await FirestorePaths.userDoc(_firestore, uid).set({
        'browseQuizLanguages':
            languages.map((language) => language.code).toList()..sort(),
      }, SetOptions(merge: true));
      return const Ok(null);
    } on FirebaseException catch (e, st) {
      return Err(
        FriendlyError.from(
          e,
          st,
          context: 'save-browse-quiz-languages',
          fallback: UnknownFailure(e.message ?? e.code),
        ),
      );
    } catch (e, st) {
      return Err(
        FriendlyError.from(e, st, context: 'save-browse-quiz-languages-failed'),
      );
    }
  }

  List<String> _stringList(Object? value) =>
      (value as List<dynamic>? ?? const []).map((e) => e.toString()).toList();
}
