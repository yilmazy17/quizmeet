import 'dart:io';

import '../../../../core/utils/result.dart';
import '../../../../shared/domain/user_photo.dart';
import '../entities/onboarding_draft.dart';

abstract class OnboardingRepository {
  /// Uploads a single photo slot immediately on selection and returns its
  /// download URL, so each slot can show its own upload progress rather
  /// than blocking the whole flow until final submit.
  Future<Result<UserPhoto>> uploadPhoto({
    required File file,
    required int slotIndex,
  });

  /// Creates/overwrites the user's Firestore profile document from the
  /// completed draft and marks onboarding complete.
  Future<Result<void>> submitOnboarding(OnboardingDraft draft);

  /// Whether `users/{uid}` already has `onboardingComplete: true` — drives
  /// the app-level routing gate between onboarding and the main app.
  Future<Result<bool>> checkOnboardingComplete(String uid);
}
