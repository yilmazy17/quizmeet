import 'dart:io';

import '../../../../core/utils/result.dart';
import '../../../onboarding/domain/entities/gender.dart';
import '../../../onboarding/domain/entities/onboarding_draft.dart';
import '../entities/profile.dart';

abstract class ProfileRepository {
  Future<Result<Profile>> fetchProfile();

  Future<Result<void>> updateName(String name);

  Future<Result<void>> updateBirthday(DateTime birthday);

  Future<Result<void>> updateGender(Gender gender);

  /// Writes the whole `extendedInfo` map in one go — same shape onboarding
  /// writes it in, so a single-field edit still sends every field.
  Future<Result<void>> updateExtendedInfo(ExtendedInfoDraft info);

  Future<Result<String>> uploadPhoto({required File file, required int slotIndex});

  /// Writes the whole 5-slot photo list (a slot edit/removal is computed
  /// locally by the caller and sent as the full list — Firestore has no
  /// atomic "set array index" operation).
  Future<Result<void>> updatePhotos(List<String?> photos);

  Future<Result<void>> signOut();

  /// Permanently deletes the account: owned quizzes, every match/chat this
  /// account is part of (either side), Storage photos, the `users/{uid}`
  /// doc, and finally the Auth user itself. Irreversible.
  Future<Result<void>> deleteAccount();
}
