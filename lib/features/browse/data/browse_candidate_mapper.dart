import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/utils/name_utils.dart';
import '../../../shared/domain/user_photo.dart';
import '../../onboarding/domain/entities/extended_info_options.dart';
import '../domain/entities/browse_candidate.dart';

/// Shared `users/{uid}` doc -> [BrowseCandidate] mapping, used by both
/// `BrowseRepositoryImpl` (candidates from the discovery pool) and
/// `ChatRepositoryImpl` (a matched counterparty's full profile) so the
/// extended-info/age/enum-parsing logic only lives in one place.
BrowseCandidate mapUserDocToBrowseCandidate({
  required String uid,
  required Map<String, dynamic> data,
  required int commonCategoryCount,
  required List<String> categoryIds,
  required String activeQuizId,
  double? distanceKm,
}) {
  final name = data['name'] as String?;
  // Only moderator-approved photos may leave the owning user's profile.
  // This mapper is shared by Discover and matched Chat profiles, so pending
  // or rejected photos stay hidden in both places.
  final photos = verifiedUserPhotosFromFirestore(
    data['photos'],
  ).map((photo) => photo.url).toList();
  final extendedInfo =
      data['extendedInfo'] as Map<String, dynamic>? ?? const {};

  return BrowseCandidate(
    uid: uid,
    displayName: (name != null && name.trim().isNotEmpty)
        ? firstNameOf(name)
        : uid,
    commonCategoryCount: commonCategoryCount,
    activeQuizId: activeQuizId,
    categoryIds: categoryIds,
    mainPhotoUrl: photos.isEmpty ? null : photos.first,
    photoUrls: photos,
    distanceKm: distanceKm,
    locationDisplayName: _orNull(data['locationDisplayName'] as String?),
    age: _ageFromBirthday(data['birthday'] as Timestamp?),
    job: _orNull(extendedInfo['job'] as String?),
    school: _orNull(extendedInfo['school'] as String?),
    height: (extendedInfo['height'] as num?)?.toInt(),
    relationshipGoal: _enumFromName(
      RelationshipGoal.values,
      extendedInfo['relationshipGoal'],
    ),
    smoking: _enumFromName(SmokingStatus.values, extendedInfo['smoking']),
    drinking: _enumFromName(DrinkingStatus.values, extendedInfo['drinking']),
    religion: _orNull(extendedInfo['religion'] as String?),
    zodiacSign: _enumFromName(ZodiacSign.values, extendedInfo['zodiacSign']),
  );
}

String? _orNull(String? value) =>
    (value == null || value.trim().isEmpty) ? null : value.trim();

T? _enumFromName<T extends Enum>(List<T> values, Object? raw) {
  if (raw is! String) return null;
  for (final value in values) {
    if (value.name == raw) return value;
  }
  return null;
}

int? _ageFromBirthday(Timestamp? birthday) {
  if (birthday == null) return null;
  final date = birthday.toDate();
  final now = DateTime.now();
  var age = now.year - date.year;
  if (now.month < date.month ||
      (now.month == date.month && now.day < date.day)) {
    age -= 1;
  }
  return age;
}
