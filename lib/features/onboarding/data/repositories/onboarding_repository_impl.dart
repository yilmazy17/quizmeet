import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/friendly_error.dart';
import '../../../../core/utils/result.dart';
import '../../../../services/auth_service.dart';
import '../../../../services/firestore_paths.dart';
import '../../../../services/storage_service.dart';
import '../../../../shared/domain/user_photo.dart';
import '../../domain/entities/onboarding_draft.dart';
import '../../domain/repositories/onboarding_repository.dart';

class OnboardingRepositoryImpl implements OnboardingRepository {
  OnboardingRepositoryImpl({
    required AuthService authService,
    required StorageService storageService,
    FirebaseFirestore? firestore,
  }) : _authService = authService,
       _storageService = storageService,
       _firestore = firestore ?? FirestorePaths.instance;

  final AuthService _authService;
  final StorageService _storageService;
  final FirebaseFirestore _firestore;

  String get _uid => _authService.currentUser!.uid;

  @override
  Future<Result<UserPhoto>> uploadPhoto({
    required File file,
    required int slotIndex,
  }) async {
    try {
      final photoId =
          'photo_${DateTime.now().microsecondsSinceEpoch}_$slotIndex';
      final url = await _storageService.uploadUserPhoto(
        uid: _uid,
        photoId: photoId,
        file: file,
      );
      return Ok(UserPhoto.pending(id: photoId, url: url, order: slotIndex));
    } catch (e, st) {
      return Err(FriendlyError.from(e, st, context: 'photo-upload-failed'));
    }
  }

  @override
  Future<Result<void>> submitOnboarding(OnboardingDraft draft) async {
    try {
      final user = _authService.currentUser!;
      await FirestorePaths.userDoc(_firestore, user.uid).set({
        'name': draft.fullName.trim(),
        'birthday': draft.birthday == null
            ? null
            : Timestamp.fromDate(draft.birthday!),
        'gender': draft.gender?.name,
        'interestedInGender': draft.interestedInGender?.name,
        'meetableByGender': draft.meetableByGender?.name,
        'photos': userPhotoSlotsToFirestore(draft.photos),
        'extendedInfo': {
          'job': _orNull(draft.extendedInfo.job),
          'school': _orNull(draft.extendedInfo.school),
          'height': draft.extendedInfo.height,
          'relationshipGoal': draft.extendedInfo.relationshipGoal?.name,
          'smoking': draft.extendedInfo.smoking?.name,
          'drinking': draft.extendedInfo.drinking?.name,
          'religion': _orNull(draft.extendedInfo.religion),
          'zodiacSign': draft.extendedInfo.zodiacSign?.name,
        },
        'activeQuizId': null,
        'premiumTier': 'free',
        'dailySolveCount': 0,
        'dailySolveResetAt': null,
        'blockedUserIds': <String>[],
        'isBanned': false,
        'bannedUntil': null,
        'authProvider': _providerId(
          user.providerData.isNotEmpty
              ? user.providerData.first.providerId
              : null,
        ),
        'email': user.email,
        'createdAt': FieldValue.serverTimestamp(),
        'lastActiveAt': FieldValue.serverTimestamp(),
        'onboardingComplete': true,
      }, SetOptions(merge: true));
      return const Ok(null);
    } on FirebaseException catch (e, st) {
      return Err(
        FriendlyError.from(
          e,
          st,
          context: 'onboarding-submit',
          fallback: UnknownFailure(e.message ?? e.code),
        ),
      );
    } catch (e, st) {
      return Err(
        FriendlyError.from(e, st, context: 'onboarding-submit-failed'),
      );
    }
  }

  @override
  Future<Result<bool>> checkOnboardingComplete(String uid) async {
    try {
      final snapshot = await FirestorePaths.userDoc(_firestore, uid).get();
      return Ok(snapshot.data()?['onboardingComplete'] == true);
    } on FirebaseException catch (e, st) {
      return Err(
        FriendlyError.from(
          e,
          st,
          context: 'onboarding-status-check',
          fallback: UnknownFailure(e.message ?? e.code),
        ),
      );
    } catch (e, st) {
      return Err(
        FriendlyError.from(e, st, context: 'onboarding-status-check-failed'),
      );
    }
  }

  String? _orNull(String value) => value.trim().isEmpty ? null : value.trim();

  String _providerId(String? firebaseProviderId) {
    return switch (firebaseProviderId) {
      'apple.com' => 'apple',
      'phone' => 'phone',
      _ => 'google',
    };
  }
}
